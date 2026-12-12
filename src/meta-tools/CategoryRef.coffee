# ONE METHOD CATEGORY OF ONE CLASS: the category `name` of the class whose prototype is `holder` (its
# record's categories, Class.categories: docs/architecture/method-categories.md), or, with no name,
# "all" of that class's members, or, named SCRIPTING_API_ROW, the class's scripting-API calls, its methods
# its own text marks (Class.isAScriptingApiCall): a row computed as "all" is, standing for no category the
# text names, so each of those methods stays in its own category too. A row of a class's Categories list
# (ObjectListWdgt._categoriesOfMySubject: "all" first, then "scripting API" where the class marks a call of
# its own, then the class's categories in order), and the subject of the
# inspector chosen there, which offers one view, the members of my holder's class (InspectorWdgt._views
# asks what I answer: namesCategory). I am a VALUE, as MemberRef is: my two fields are never written
# after construction, though `holder` is a live object; a class's prototype is a well-known object to a
# copy and a save, which share it and name it by its class, so a copy and a save of an inspector on me
# carry me as an ordinary object of my class, and "all" (no name) is the absence JSON drops and my
# class's default gives back. A list of categories makes a fresh one of me at each read, so two of me
# naming one category of one class are one subject (sameSubjectAs).
#   My STEPS edit my class's categories, each a person's gesture (an add, a rename, a remove of a
# category): each through my class's meta-object, recorded, told once (addCategoryNamed, renameTo, remove).
# What stands on a category follows its rename and lets go of its removal by asking me where my category
# stands now (asItStandsNow), at the code change every step tells.
class CategoryRef

  # the prototype of the class whose category I am: a live object, read where it is
  holder: undefined
  # my category's name, as the class's record keeps it, or undefined for "all": every member of the class;
  # or SCRIPTING_API_ROW for the class's scripting-API calls
  name: undefined

  # THE NAME OF THE ROW of a class's scripting-API calls, what the row reads as data, never re-cased: words no
  # category can be named (Class.isACategoryName: lower-case words), so the row is never told from a category's
  @SCRIPTING_API_ROW: "scripting API"

  # THE CATEGORIES A CLASS'S LIST SHOWS, by name, in its order: undefined for "all" first (every member of the
  # class), then SCRIPTING_API_ROW while the class marks a call of its own (Class.scriptingApiCallNames), then
  # each category of the class's record, in the order a reader meets them (Class.categories). The one statement
  # of that list: a class's list builds its rows from it (ObjectListWdgt._categoriesOfMySubject), and the code
  # browser's opener at a category refuses a name it does not hold (InspectorBrowserWdgt.whyCannotStandOn).
  @namesListedFor: (theClass) ->
    calls = if theClass.scriptingApiCallNames().length > 0 then [CategoryRef.SCRIPTING_API_ROW] else []
    [undefined].concat calls, theClass.categories()

  #: initialization

  # The class's prototype and the category's name are my identity, my two positional parameters; "all"
  # is made with the prototype alone.
  constructor: (@holder, @name) ->

  #: printing

  # what an inspector titles me, how a list's row reads me, and how a browser's trail names my step
  # (Utils.colloquialNameOf asks): my category's name, as DATA, never re-cased ("choosing"), "scripting API"
  # as it is written (SCRIPTING_API_ROW), or "all"
  colloquialName: -> @name ? "all"

  #: comparing

  # Do I name the same category of the same class as `other`? I ask `other` the question of my own kind
  # (namesCategory), never its type, and only my kind answers it, so no other value that holds a
  # `holder` and a `name` (a member's reference) is ever the same subject as I am -- asked of a value
  # alone (InspectorWdgt.isAValueOfTheTool): my class's prototype answers it too, and is a class, no
  # category. Asked by an inspector (InspectorWdgt.showsSubject) and by a list finding a row's value
  # again in a fresh read (ObjectListWdgt._objectOfRow).
  sameSubjectAs: (other) ->
    InspectorWdgt.isAValueOfTheTool(other) and other.namesCategory?(@holder, @name) is true

  # Do I name the category `name` of the class whose prototype is `holder` (undefined: "all")? What a
  # value of my kind answers, asked by sameSubjectAs of the other value, and, by its presence, by an
  # inspector of its subject to offer it its one view (InspectorWdgt._views).
  namesCategory: (holder, name) ->
    holder is @holder and name is @name

  #: category editing

  # MY STEPS, each ONE of a person's gestures on my class's categories: the meta-object's edit
  # (Class.addCategory, renameCategory, removeCategory: my class's stores alone, compiling nothing and
  # telling no one), its ONE record where a world snapshot needs it (SourceEditsRegistry: the list an add
  # or a remove leaves, recordCategories; a rename, recordCategoryRename), and ONE notification
  # (WorldWdgt.noteCodeChanged, which every widget hears, the verbs of a class's categories lists among
  # them: ObjectListWdgt._codeChangedNoSettle), answering the category it made or renamed as it now exists (one
  # of me on my holder, under its name), a removal nothing. A step that will not act changes
  # nothing, records nothing and tells no one, and throws a Refusal saying why, which a list's gesture
  # says beside the hand (Refusal.saidBy) and a script catches; a rename to my own name, which
  # has nothing to do, answers false.

  # A CATEGORY NAMED `name` at the end of my class's list, standing empty until a method is filed in it:
  # the step of my class's categories as a whole, which reads my holder alone, so any of me on my class
  # takes it alike, "all" among us. Refused, thrown, a name that can be no new category
  # (whyNameCannotBeTaken).
  # scripting API
  addCategoryNamed: (name) ->
    Refusal.throwIfAny @whyNameCannotBeTaken name, "a new category"
    theClass = @holder.constructor.class
    theClass.addCategory name
    world?.sourceEditsRegistry?.recordCategories? @holder, theClass.categoryNames
    world.noteCodeChanged()
    new CategoryRef @holder, name

  # My category renamed `name` (Class.renameCategory): its entry in my class's list renamed where it
  # stands, and every member filed under it refiled under `name`, none recompiled. Refused, thrown: a
  # rename of "all", or of a category my class has no more (whyItCannotBeRenamed), which no button runs
  # (a disabled one says why instead, through ObjectListWdgt.whyVerbDoesNotApply); then a name that can
  # be no category of my class's (whyNameCannotBeTaken). Between the two, a rename to my own name
  # changes nothing, so it does nothing, says nothing and answers false, as a member's rename to its own
  # name does (MemberRef.rename). I still name the old category, being a value: a list reads its
  # categories again after the step, a fresh one of me naming the new, and what stands on the old one
  # follows to the new (asItStandsNow).
  # scripting API
  renameTo: (name) ->
    Refusal.throwIfAny @whyItCannotBeRenamed()
    return false  if name is @name
    Refusal.throwIfAny @whyNameCannotBeTaken name, "a rename"
    @holder.constructor.class.renameCategory @name, name
    world?.sourceEditsRegistry?.recordCategoryRename? @holder, @name, name
    world.noteCodeChanged()
    new CategoryRef @holder, name

  # My category taken off my class's list (Class.removeCategory), only while it is EMPTY: no method of my
  # class stands in it (whyItCannotBeRemoved; a field filed there stays filed, and keeps it in no list).
  # A category a method stands in, "all", and a category my class has no more stay as they are, refused,
  # thrown: no button runs this step then, and a disabled one says why instead (through
  # ObjectListWdgt.whyVerbDoesNotApply).
  # scripting API
  remove: ->
    Refusal.throwIfAny @whyItCannotBeRemoved()
    theClass = @holder.constructor.class
    theClass.removeCategory @name
    world?.sourceEditsRegistry?.recordCategories? @holder, theClass.categoryNames
    world.noteCodeChanged()
    return

  # WHY A NAME A PERSON GAVE a category of my class -- a new one's, a rename's -- CANNOT BE TAKEN, in
  # words placed for a bubble, or undefined where it can: no category's name (Class.isACategoryName:
  # lower-case words, one space between two, none of them opening with "extends", and never "all", the
  # browser's row of every member, which a category of that name could not be told from), or the name of
  # one of my class's categories already (Class.categories), which the new category or the rename
  # (`noun`) would take over. The meta-object's own two rules, asked before its verb is, so its refusal
  # and mine cannot disagree, the name quoted, as a message that starts with a member's name quotes it
  # (MemberRef.whyNameCannotBeTaken says why: a pop-up capitalises its first character, and a
  # category's name is lower-case data). My steps throw it (addCategoryNamed, renameTo). A query.
  whyNameCannotBeTaken: (name, noun) ->
    if !Class.isACategoryName name
      '"' + name + '" is no category\nname: lower-case words,\none space between two,\nnone opening with\n"extends", and\nnever "all"'
    else if name in @holder.constructor.class.categories()
      '"' + name + '" is a category\nalready: ' + noun + "\nreplaces none"

  # Do I name one of my class's categories as it stands (Class.categories)? Not "all", which is no
  # category, nor one a step renamed or removed since a list read me, which it shows until it reads its
  # categories again.
  _namesACategoryOfMyClass: ->
    @name? and @name in @holder.constructor.class.categories()

  # WHY MY STEPS CANNOT ACT ON ME NOW, in words placed for a tooltip and a bubble, or undefined where
  # they can: a rename, while I name one of my class's categories as it stands -- never "all", every
  # member of my class, nor a category a step renamed or removed since a list read me
  # (_namesACategoryOfMyClass); a removal, while that category is also EMPTY, no method of my class
  # standing in it (Class.methodsFiledUnder, the methods a category's list lists). The one statement of
  # each, which my step throws before it acts (renameTo, remove) and a categories list's verbs
  # band asks as it reflects its buttons and at a press on a disabled one
  # (ObjectListWdgt.whyVerbDoesNotApply), so a button stands enabled exactly where its press would act,
  # and says why where it would not. My category's name quoted, as a message that starts with a
  # member's name quotes it (whyNameCannotBeTaken says why). Queries.
  whyItCannotBeRenamed: ->
    @_whyIAmNoCategoryToChange "renamed"

  whyItCannotBeRemoved: ->
    reason = @_whyIAmNoCategoryToChange "removed"
    return reason  if reason?
    count = @holder.constructor.class.methodsFiledUnder(@name).length
    return undefined  if count is 0
    '"' + @name + '" holds ' + count + (if count is 1 then " method" else " methods") + ":\nonly an empty category\ncan be removed"

  # why I name no category of my class a step could change (`done`: "renamed", "removed"), or undefined
  # where I name one (_namesACategoryOfMyClass): "all", the row of my class's scripting-API calls
  # (SCRIPTING_API_ROW), each a row no text names, or a category my class has no more
  _whyIAmNoCategoryToChange: (done) ->
    className = @holder.constructor.name
    unless @name?
      return '"all" is every member\nof ' + className + ": it cannot\nbe " + done
    if @name is CategoryRef.SCRIPTING_API_ROW
      return '"scripting API" is the\ncalls ' + className + "\nmarks: it cannot\nbe " + done
    unless @_namesACategoryOfMyClass()
      return '"' + @name + '" is no category\nof ' + className + " now"
    undefined

  #: comparing

  # ME AS MY CATEGORY STANDS NOW, after a step in any list or in none: myself while I name "all" or one
  # of my class's categories (_namesACategoryOfMyClass), and, as the row of my class's scripting-API calls
  # (SCRIPTING_API_ROW), while my class marks a call of its own (Class.scriptingApiCallNames: a Save that
  # takes its last marker away takes the row with it); a fresh one of me on the new name when a RENAME
  # just gave my category that name (SourceEditsRegistry.categoryJustRenamedTo: the world's last source
  # edit, when it is that rename -- a step records its edit, then tells every widget once, so what hears
  # that telling finds the step's record last); undefined when my category is gone (a Remove, which only
  # an empty category takes; a method moved out of a category only it stood in). Asked at a code change
  # (WorldWdgt.noteCodeChanged) by what stands on a category -- a categories list's choice, the inspector
  # chosen there, a category's member list -- so each follows a rename and lets go of a removal, never
  # by a path of its own. A query: I am a value, and stay as I am.
  asItStandsNow: ->
    if @name is CategoryRef.SCRIPTING_API_ROW
      return (if @holder.constructor.class.scriptingApiCallNames().length > 0 then @ else undefined)
    return @  unless @name? and !@_namesACategoryOfMyClass()
    to = world?.sourceEditsRegistry?.categoryJustRenamedTo? @holder, @name
    new CategoryRef @holder, to  if to? and to in @holder.constructor.class.categories()
