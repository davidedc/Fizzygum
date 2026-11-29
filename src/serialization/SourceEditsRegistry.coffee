# SourceEditsRegistry — a per-world log of in-world SOURCE edits, so a whole-world snapshot
# can carry them and replay them on restore. Lives at world.sourceEditsRegistry. See
# docs/architecture/serialization-duplication-reference.md §12.
#
# TWO scopes of edit, each recorded by the person's GESTURE that makes it, never by the verb it
# drives (the product calls those verbs as plumbing too, which no one edited) -- and, once, by a world
# LOAD: a member of the page it could not return to boot, which the loaded world still runs, is recorded
# as that member's edit would have been (recordMembersStillRunning), so a save carries the code it runs:
#   - "instance": a single widget's method rewritten by an inspector's Save
#     (MemberRef.save). These ALSO ride the serializer for free — the injected function
#     keeps its source (Widget.keptSourceOf), serialized as {"$src"} and re-injected on restore (§5). The
#     registry's marginal value here is auditability (a durable record of what was edited).
#   - "class": a class PROTOTYPE's member edited (Class.applyMemberEdit) or removed
#     (Class.removeMember, record flagged `deleted: true`) through an inspector's edit
#     steps (ClassMemberRef). This is the ESSENTIAL case: nothing else records it — a class
#     edit mutates the live prototype but leaves no serializable trace (§2.7). The snapshot
#     embeds it and REPLAYS it against the destination prototypes BEFORE deserialization, so
#     restored shells (Object.create(prototype)) already see the edited methods. A class's own
#     comment, its category list and a rename of one of its categories are class records too
#     (Class.setClassComment, setCategories, renameCategory), replayed in the same order: a class's
#     comment recorded by a person's Save of it (ClassCommentRef.save), its category list by a
#     person's Add… or Remove of a category, as the meta-object's verb leaves it (Class.addCategory,
#     removeCategory), and a category's rename by a person's Rename… of it, ONE record, applied in
#     the class's stores alone as the rename was (Class.renameCategory: every member filed under the
#     old name refiled under the new, none recompiled). A class made at run time is a class record
#     too: its DEFINITION, recorded by a person's Add… of the class (PackageRef.addClassNamed, once
#     Class.makeAtRunTime made it), ONE record before any edit of its members, which can be made only
#     once the class is; such a class forgotten -- a person's Remove of it, a load whose world does
#     not define it -- leaves no record of it at all (forgetRecordsOfClass).
# In the class scope, an ADD is an edit whose source is "undefined", and a member's RENAME is two records: an
# edit under the new name, then a removal of the old. A class's member sources are its CURRENT ones
# and its prototype follows from them (Class.coffee, "live member editing"), so replaying the
# records in order, from boot, reproduces the session's live members exactly -- and a load first
# returns the page to boot (returnThePageToBootSources).
#
# A record is plain JSON, embedded verbatim in the world envelope's `world.sourceEdits`:
#   - an instance edit: {scope: "instance", className, uniqueID?, propertyName, source};
#   - a class member's edit or removal: {scope: "class", className, propertyName, source | deleted: true,
#     comment?, category?} -- the member's comment and category only where the edit SET them ("" for
#     none): an edit that kept them carries neither, and its replay keeps them too;
#   - a class's comment: {scope: "class", className, classComment} ("" for none);
#   - a class's category list: {scope: "class", className, categories: [names]};
#   - a rename of a class's category: {scope: "class", className, renamesCategory: name, to: name};
#   - a class's definition: {scope: "class", className, defines: {source, part}} -- its defining text
#     (definingText, the one line a class made at run time is made from) and the part of its package.
# A world LOAD reads a file's definitions before it changes anything: it vets them as a whole
# (whyItsDefinitionsCanNeverBeMade), makes the classes this page does not have before its teardown
# (defineTheClassesStillAbsent), and forgets every class made here that the loaded world does not
# define (returnThePageToBootSources) -- or, refused once it made them, the ones it made
# (forgetClassesMadeFor): a class made here stands while the world's registry defines it.
class SourceEditsRegistry

  constructor: ->
    @records = []

  # record an instance-scope edit (from an inspector's Save, MemberRef.save): a holder WITH AN IDENTITY,
  # a widget's (its uniqueIDString), so the record names the one object edited. A holder with none (a
  # paint tool, DrawingToolBase: the person's, whose edit the world snapshot's user record carries
  # whole) is no one this record could name, and is not recorded.
  recordInstanceEdit: (widget, propertyName, source) ->
    return unless widget?.uniqueIDString? and propertyName?
    @records.push
      scope: "instance"
      className: widget.constructor?.name
      uniqueID: widget.uniqueIDString?()
      propertyName: propertyName
      source: source
    return

  # record a class-scope edit (from ClassMemberRef's class edit step, _editClassMember: an
  # inspector's Save, Add…, Duplicate…, Rename… and a method's move to a category,
  # ClassMemberRef.moveToCategory; `classPrototype` is the prototype the edit was
  # evaluated against — its constructor is the class). opts.comment and opts.category are the
  # member's comment and category where the edit SET them ("" for none), each written only then.
  recordClassEdit: (classPrototype, propertyName, source, opts = {}) ->
    return unless classPrototype? and propertyName?
    record =
      scope: "class"
      className: classPrototype.constructor?.name
      propertyName: propertyName
      source: source
    record.comment = opts.comment if opts.comment?
    record.category = opts.category if opts.category?
    @records.push record
    return

  # record a class-scope member REMOVAL (from ClassMemberRef's class removal step, _removeClassMember:
  # an inspector's Remove and Rename…; the prototype names the class, as above).
  recordClassMemberRemoval: (classPrototype, propertyName) ->
    return unless classPrototype? and propertyName?
    @records.push
      scope: "class"
      className: classPrototype.constructor?.name
      propertyName: propertyName
      deleted: true
    return

  # record a class's COMMENT replaced whole (from a person's Save of it, ClassCommentRef.save, once the
  # meta-object took it: Class.setClassComment; the prototype names the class, as above): its text, ""
  # for none.
  recordClassComment: (classPrototype, text) ->
    return unless classPrototype? and typeof text is "string"
    @records.push
      scope: "class"
      className: classPrototype.constructor?.name
      classComment: text
    return

  # record a class's CATEGORY LIST as a person's Add… or Remove of a category leaves it (their steps,
  # CategoryRef.addCategoryNamed and remove, once the meta-object took it: Class.addCategory,
  # removeCategory; the prototype names the class, as above): the whole list, which a replay sets as it
  # is (Class.setCategories).
  recordCategories: (classPrototype, names) ->
    return unless classPrototype? and Array.isArray names
    @records.push
      scope: "class"
      className: classPrototype.constructor?.name
      categories: names.slice()
    return

  # record a person's RENAME of a class's category (its step, CategoryRef.renameTo, once the meta-object
  # took it: Class.renameCategory; the prototype names the class, as above): one record for the gesture,
  # which a replay applies as the rename was made, in the class's stores alone.
  recordCategoryRename: (classPrototype, from, to) ->
    return unless classPrototype? and typeof from is "string" and typeof to is "string"
    @records.push
      scope: "class"
      className: classPrototype.constructor?.name
      renamesCategory: from
      to: to
    return

  # record a class's DEFINITION (from a person's Add… of a class, PackageRef.addClassNamed, once
  # Class.makeAtRunTime made it; the prototype names the class, as above): its defining text
  # (definingText) and the part of its package, which it was made in. ONE record for the gesture,
  # before any record of the class's members.
  recordClassDefinition: (classPrototype, source, part) ->
    return unless classPrototype? and typeof source is "string" and typeof part is "string"
    @records.push
      scope: "class"
      className: classPrototype.constructor?.name
      defines: {source: source, part: part}
    return

  # EVERY RECORD OF THE CLASS NAMED `name` FORGOTTEN -- its definition, every edit of its members, of its
  # comment and of its category list, and every edit of a widget of it: a class made here that is
  # forgotten, on any path (Class.forgetMadeAtRunTime, the one forget: a person's Remove, a load's return
  # to boot or its refusal), is as if it had never been made, so no save carries a record of it and no
  # replay from boot makes it again. Forgotten, never answered by a record of the removal: the records
  # replayed from boot make exactly the classes they define.
  forgetRecordsOfClass: (name) ->
    @records = (r for r in @records when r.className isnt name)
    return

  # THE NAME A RENAME JUST GAVE the category `name` of the class whose prototype is `classPrototype`: my
  # LAST record's new name, when that record is the rename of that very category of that class, else
  # undefined. A person's Rename… records its one record, then tells every widget once (CategoryRef.renameTo,
  # WorldWdgt.noteCodeChanged), so whatever hears that telling finds the rename last here, and a category
  # gone by any other step (a Remove; a method moved out of the one category it kept alive) finds that
  # step's record last instead. Only the last record is read, never an older rename: a name a rename freed
  # may have been given to another category since. Asked by a category's value (CategoryRef.asItStandsNow),
  # for what stands on a category to follow its rename. A query.
  categoryJustRenamedTo: (classPrototype, name) ->
    last = @records[@records.length - 1]
    last.to  if last?.scope is "class" and last.className is classPrototype?.constructor?.name and last.renamesCategory is name

  # the plain-JSON records embedded in a world snapshot (copies, so a later live edit can't mutate
  # an already-serialized array: a record's fields are primitives but a category list and a
  # definition, each copied with it).
  serializableRecords: ->
    for r in @records
      copy = Object.assign {}, r
      copy.categories = r.categories.slice() if r.categories?
      copy.defines = Object.assign {}, r.defines if r.defines?
      copy

  # CAN THIS BUILD REPLAY class-scope edits at all? (arc 5)
  #
  # The replay drives the META-SYSTEM -- Class.applyMemberEdit / removeMember -- and the meta-system
  # is not in the pre-compiled image: of the classes the boot defines, Class is the one absent from
  # it (it is what compiled everything else), so it arrives only from the class source directory -- with the reflective
  # layer, or alone ahead of a lazy part's load. An artifact built with sources: "none" ships no
  # Class, and can therefore never replay these records, no matter how long it waits.
  #
  # ⚠ This asks about the CAPABILITY, not the build flag, deliberately: it is the actual
  # precondition, and it keeps a BUILDFLAG out of class code (no other class reads one). It is asked
  # once a load has brought the reflective layer in wherever it can come (Deserializer.loadWhatItNeeds,
  # before the replay), so by then `Class?` is false only where the layer can never arrive. Whether
  # the layer has ARRIVED is a different question, reflectiveLayerIsLoaded's: Class alone does not
  # bring the eager classes' member maps.
  @canReplaySourceEdits: -> Class?

  # ===== a class's definition: its one line, and the name it gives =====
  # A class a person adds at run time (PackageRef.addClassNamed) is made (Class.makeAtRunTime) from ONE
  # LINE, its defining text (definingText), which holds no member -- a class made here gets its
  # members by edits, each recorded as any class's are -- and its definition record carries that line
  # (recordClassDefinition). A file's text is untrusted, and a class's text runs code as the class is
  # made (its statics' values), so nothing but this one line is ever made into a class, wherever the
  # text comes from: a person's name, or a file's record (isARecord). The grammar and the name rule
  # live HERE, with the record, and ask nothing of the meta-system: a load reads a file's definitions
  # before it changes anything on every build -- on one with no meta-system, and on a pre-compiled one
  # before the reflective layer brings Class (isARecord; namesOfTheCodeEditedIn, for the superclass
  # whose part comes first; whyItsDefinitionsCanNeverBeMade) -- and the make holds its text to the same
  # two rules (Class._whatAClassMadeHereIs).

  # IS `name` A CLASS'S NAME, as a class made here is named: a capital letter, then letters and
  # digits. Every reserved word of JavaScript and CoffeeScript opens with a lower-case letter, so
  # none is one. A query of the text alone: whether the page holds a class or anything else under
  # it is nameIsTaken's question.
  @isAClassName: (name) ->
    typeof name is "string" and /^[A-Z][A-Za-z0-9]*$/.test name

  # IS `name` TAKEN, so that no class made here may be named by it: anything the page's `window`
  # answers under it -- a class, a browser's global (`Audio`), an inherited name (`toString`), an
  # accessor (`location`) --, a class of the build's PARTITION, every part of it, shipped here or not
  # -- one a part this build ships can provide (PartsRegistry.canEverProvideClass: a lazy part's not
  # loaded yet among them, whose batch would store its own text over a class made here under its
  # name), and one of a part this build does not ship (PartsRegistry.isAClassOfAPartNotShipped: core's
  # code names it behind an existence guard, `if Automator?`, which a class made under its name would
  # turn true) --, or a name the source vault holds a text under (a part's batch arrived, its classes
  # not made yet). Build data and the page alone, never what any code names: the same answer at an
  # Add, at the make, and at a load's first look, on every build, before any part or meta-system
  # arrives. A query.
  @nameIsTaken: (name) ->
    name of window or SourceEditsRegistry.isTakenByAClass name

  # IS `name` TAKEN BY A CLASS -- the part of nameIsTaken's answer that is a class's, which a refusal
  # tells from any other name the page holds (PackageRef._whyANewClassCannotBeNamed: "is a class
  # already", where any other name is the page's): a class the page has (classNamed), a class of the
  # build's partition, shipped here or not, or a name the source vault holds a text under. Build data
  # and the page alone, as nameIsTaken. A query.
  @isTakenByAClass: (name) ->
    classNamed(name)? or world.parts.canEverProvideClass(name) or world.parts.isAClassOfAPartNotShipped(name) or SourceVault.get(name)?

  # THE DEFINING TEXT of a class named `name` (isAClassName): `class <name>`, a class with no
  # superclass, or, where `superclassName` names one, that line with its `extends` clause naming
  # it. The one text a class made here is made from (Class.makeAtRunTime) and a file records
  # (recordClassDefinition).
  @definingText: (name, superclassName) ->
    if superclassName? then "class " + name + " extends " + superclassName else "class " + name

  # THE NAMES A DEFINING TEXT GIVES, {name, superclassName} (superclassName undefined for a class
  # with no superclass), or undefined where `text` is no defining text, exactly as definingText
  # writes one: one line, `class`, one space, a class's name (isAClassName), and, for a subclass,
  # one space, `extends`, one space, its superclass's name, nothing before or after. Pure: it reads
  # the text alone.
  @namesInADefiningText: (text) ->
    match = /^class (\S+)(?: extends (\S+))?$/.exec text  if typeof text is "string"
    return undefined  unless match? and SourceEditsRegistry.isAClassName(match[1]) and (!match[2]? or SourceEditsRegistry.isAClassName match[2])
    {name: match[1], superclassName: match[2]}

  # Is `r` a record as the header above writes one (and serializableRecords hands a save), by its
  # SHAPE: a plain object with its scope and the code it names -- a class's name, an instance edit's
  # class (with the widget's unique id where it had one) -- and then an instance edit's member and
  # source, or one of a class record's five kinds (_isAClassRecordsBody), a definition's text held to
  # its one grammar (namesInADefiningText). Asked of every record a world file carries, before the
  # load changes anything (Deserializer._worldSectionProblem), on every build, the ones with no
  # meta-system included -- so it reads shape alone, and asks nothing of Class. What a record's note
  # SAYS is judged where its rule lives: a category's name as the load vets the file
  # (malformedCategoryIn); whether the classes a file defines can be made here, by what the page and
  # the build hold, as the load vets it too (whyItsDefinitionsCanNeverBeMade); a comment's lines, and
  # a list's names being distinct, by the meta-object as the replay applies the record, as a source's
  # code is.
  @isARecord: (r) ->
    return false unless r? and typeof r is "object" and !Array.isArray(r) and SourceEditsRegistry._isAName r.className
    switch r.scope
      when "class" then SourceEditsRegistry._isAClassRecordsBody r
      when "instance" then (!r.uniqueID? or typeof r.uniqueID is "string") and SourceEditsRegistry._isAMembersEdit r
      else false

  # a text that names something -- a class, a member -- as a record writes it: never empty
  @_isAName: (value) ->
    typeof value is "string" and value.length > 0

  # a member's edit or removal: the member's name, and its source unless it is a removal
  @_isAMembersEdit: (r) ->
    SourceEditsRegistry._isAName(r.propertyName) and (r.deleted is true or typeof r.source is "string")

  # A class record is ONE of five kinds, by the field it carries -- exactly one of the five fields
  # below, never two: a member's edit or removal (`propertyName`, with its comment and its category,
  # where it carries them, texts: "" is none), the class's comment (`classComment`, a text), the
  # class's category list (`categories`, a list of texts), a rename of one of its categories
  # (`renamesCategory`, the name it renames, a text, with `to`, the name it gives, a text), or the
  # class's definition (`defines`, _isADefinition).
  @_isAClassRecordsBody: (r) ->
    isATextOrAbsent = (value) -> !value? or typeof value is "string"
    return false unless [r.propertyName, r.classComment, r.categories, r.renamesCategory, r.defines].filter((field) -> field?).length is 1
    if r.propertyName?
      SourceEditsRegistry._isAMembersEdit(r) and isATextOrAbsent(r.comment) and isATextOrAbsent(r.category)
    else if r.classComment?
      typeof r.classComment is "string"
    else if r.categories?
      Array.isArray(r.categories) and r.categories.every (name) -> typeof name is "string"
    else if r.renamesCategory?
      typeof r.renamesCategory is "string" and typeof r.to is "string"
    else
      SourceEditsRegistry._isADefinition r

  # A class's definition as its record carries it: `defines` an object holding the class's defining
  # text, `source` -- the one line of its grammar (namesInADefiningText) giving the record's class's
  # name, and nothing else --, and the part of its package, `part`, a name. Which package this build
  # has, and whether the class can be made here, the load judges by the page
  # (whyItsDefinitionsCanNeverBeMade).
  @_isADefinition: (r) ->
    typeof r.defines is "object" and !Array.isArray(r.defines) and
      SourceEditsRegistry.namesInADefiningText(r.defines.source)?.name is r.className and
      SourceEditsRegistry._isAName r.defines.part

  # The first METHOD CATEGORY a class record names that is no category's name, or undefined: a
  # member's category ("" names none: it clears the member's), a name in a class's category list, or
  # either name of a category's rename (the one it renames, then the one it gives),
  # judged by the rule the parse reads a marker by (Class.isACategoryName: lower-case words, one
  # space between two, none of them opening with `extends`), so a file naming one is refused before
  # anything changes (Deserializer._sectionSourceEditsProblem). Asked of a record isARecord passes. The rule
  # is the meta-system's, so it judges where Class is: on a page that compiles at boot, always; on a
  # production tree, the load's re-entry once the reflective layer has come (it vets the file again,
  # still before anything changes), its first look having found no Class; a build with no
  # meta-system never applies a class record at all (canReplaySourceEdits), and its load says how
  # many it did not.
  @malformedCategoryIn: (r) ->
    return undefined unless Class? and SourceEditsRegistry.isClassLevel r
    named = if r.categories? then r.categories else if r.renamesCategory? then [r.renamesCategory, r.to] else if r.category then [r.category] else []
    (name for name in named when !Class.isACategoryName name)[0]

  # Is `record` CLASS-LEVEL -- a class-scope one, which the replay applies against the meta-system?
  # (An instance-scope one rides the {"$src"} path on its own widget, which needs only the compiler,
  # and every profile ships that.)
  @isClassLevel: (record) ->
    record?.scope is "class"

  # How many class-level records I hold: what a load's replay would apply, so the load can tell the
  # user, once, how many of them it did not (WorldWdgt.loadWorldSnapshot).
  classLevelRecordCount: ->
    (r for r in @records when SourceEditsRegistry.isClassLevel r).length

  # The code the class-level records of a world file name, by the names the build's part manifest
  # holds them by: each class's name, and the superclass a class's definition names (a name no part
  # holds is passed over: a class made here is in no manifest). What the parts pre-load brings in
  # before the replay (Deserializer.loadWhatItNeeds), so an edit of a lazy part's code finds its class
  # even when the file holds none of that part's widgets, and a class the file defines as a subclass
  # of a lazy part's class finds its superclass when it is made. (The package a definition makes its
  # class in is a part, not a class: Deserializer._partNamesIn reads it.)
  @namesOfTheCodeEditedIn: (records) ->
    names = []
    add = (name) -> names.push name if typeof name is "string" and name not in names
    for r in (records ? []) when r?.scope is "class"
      add r.className
      add SourceEditsRegistry.namesInADefiningText(r.defines?.source)?.superclassName
    names

  # THE DEFINITION RECORDS among `records` (a world file's, or a registry's), in their order: the
  # class records that carry a class's definition.
  @definitionsIn: (records) ->
    (r for r in (records ? []) when r?.scope is "class" and r.defines?)

  # The names of the classes `records` define (definitionsIn), in their order.
  @classesDefinedIn: (records) ->
    (r.className for r in SourceEditsRegistry.definitionsIn records)

  # THE CLASSES MADE HERE THAT A LOAD OF A WORLD WHOSE RECORDS ARE `records` FORGETS, by name: each
  # class this page made at run time (the source vault's mark, SourceVault.isMadeHere) that no
  # definition among them makes. A world load returns the page to how it booted
  # (returnThePageToBootSources), and no class made here stands in the page as it booted: one stands
  # after the load only where the loaded world defines it. A query.
  @classesMadeHereNotDefinedIn: (records) ->
    defined = SourceEditsRegistry.classesDefinedIn records
    (eachClass.name for eachClass in allClassFunctions() when SourceVault.isMadeHere(eachClass.name) and eachClass.name not in defined)

  # WILL A CLASS NAMED `name` STAND once a load has made what it needs, for a file whose restore asks
  # for it: one the load makes before it is asked for (`made`, the names of those definitions), or
  # one that stands or can still arrive (`canStillArrive`: a lazy part's) and that the load does not
  # forget (`forgotten`: a world load's, classesMadeHereNotDefinedIn). Asked before anything changes,
  # of each class a file uses (Deserializer._classesItUsesThatCanNeverStand) and of each superclass a
  # definition names (whyItsDefinitionsCanNeverBeMade). A query.
  @willStand: (name, made, forgotten, canStillArrive) ->
    name in made or (name not in forgotten and (classNamed(name)? or canStillArrive name))

  # WHY THE CLASSES `records` DEFINE CAN NEVER BE MADE HERE, as a clause in the form of
  # Deserializer.whyItCanNeverBeRestored, which asks it, or undefined: a world file's definitions
  # vetted as a whole before its load changes anything, each by what the page and this build hold, in
  # the file's order -- the order its load makes them in (defineTheClassesStillAbsent). Asked of records
  # isARecord passed, on every build: it reads the page, and asks nothing of the meta-system. Refused, a
  # definition of
  #   - a class the file defines already (no save writes two definitions of one class);
  #   - a name that is taken (nameIsTaken: a class this page has, a class of the build's partition,
  #     anything else the page answers under it, a text the source vault holds) -- the page's own class
  #     made here from exactly this text in exactly this package excepted (_standsAsDefined: a page
  #     loading its own save), so a class the page made under ANOTHER text or in another package is
  #     refused, in words that say what to do: the page has its own;
  #   - a class in a package this build does not have (PartsRegistry.isAvailable);
  #   - a subclass of a class that will not stand when it is made (willStand): neither one the page has
  #     and the load keeps, nor one that can still arrive (`canStillArrive`: a lazy part's), nor one an
  #     EARLIER definition of the file makes.
  @whyItsDefinitionsCanNeverBeMade: (records, canStillArrive) ->
    definitions = SourceEditsRegistry.definitionsIn records
    return undefined unless definitions.length
    forgotten = SourceEditsRegistry.classesMadeHereNotDefinedIn records
    made = []
    for r in definitions
      {name, superclassName} = SourceEditsRegistry.namesInADefiningText r.defines.source
      return "it defines " + name + " twice" if name in made
      unless SourceEditsRegistry._standsAsDefined(r) or !SourceEditsRegistry.nameIsTaken name
        return "it defines " + name + ", and this page has its own " + name + ": remove it, or load the file in a fresh page"  if SourceVault.isMadeHere name
        return "it defines " + name + ", a class or a name this build has already"
      unless world.parts.isAvailable r.defines.part
        return "it defines " + name + " in the package " + JSON.stringify(r.defines.part) + ", which this build does not have"
      if superclassName? and !SourceEditsRegistry.willStand(superclassName, made, forgotten, canStillArrive)
        return "it defines " + name + " as a subclass of " + superclassName + ", which neither this build provides nor the file defines before it"
      made.push name
    undefined

  # Does the page's class of the name `r` defines stand made here as its definition makes it -- from
  # exactly its text, in exactly its package (the part the source vault tags its text with,
  # SourceVault.partOf) -- the class a load of a world defining it keeps (whyItsDefinitionsCanNeverBeMade,
  # a page loading its own save) and its definition's replay finds (_holdsToItsDefinition)? A class
  # made here in another package is defined differently, as one made from another text is. A query.
  @_standsAsDefined: (r) ->
    classNamed(r.className)? and SourceVault.isMadeHere(r.className) and SourceVault.get(r.className) is r.defines.source and
      SourceVault.partOf(r.className) is r.defines.part

  # A WORLD LOAD'S THIRD TRIP (Deserializer.loadWhatItNeeds, after the parts and the reflective
  # layer): the classes `records` define that this page does not have, made in their order -- a
  # superclass before its subclass, as whyItsDefinitionsCanNeverBeMade holds a file to -- all or none
  # (Class.makeEachAtRunTime), BEFORE the load changes anything. A make that throws leaves none of
  # them, and the load fails as a load SerializationError in the make's words (its own rules,
  # Class._whatAClassMadeHereIs, or a class that does not stand as made). Answers undefined where
  # there is none to make, or where this build has no meta-system (canReplaySourceEdits: its replay
  # applies no class record, and its load says how many), else a promise, settled once they are made,
  # for the load to RE-ENTER on: its every check is asked again, of a page that has them, still before
  # its teardown -- and a refusal there forgets them (forgetClassesMadeFor).
  @defineTheClassesStillAbsent: (records) ->
    return undefined unless SourceEditsRegistry.canReplaySourceEdits()
    absent = (r.defines for r in SourceEditsRegistry.definitionsIn(records) when !classNamed(r.className)?)
    return undefined unless absent.length
    try
      Class.makeEachAtRunTime absent
    catch error
      return Promise.reject new SerializationError ("a class it defines could not be made: " + (error?.message ? textOfThrownValue error)), direction: "load"
    Promise.resolve()

  # A WORLD LOAD THAT STOPS BEFORE IT REPLACES ANYTHING leaves this page no class it made for itself:
  # each class `records` define (the file's) that the load's third trip made (defineTheClassesStillAbsent)
  # -- one made here that no definition of mine makes -- forgotten (Class.forgetMadeAtRunTime). A class
  # made here stands while the world's registry defines it, which is what a save of the world carries;
  # the load that made these installs no registry. I am the page's registry, asked by its world's load
  # as it refuses the file (WorldWdgt.loadWorldSnapshot).
  forgetClassesMadeFor: (records) ->
    mine = SourceEditsRegistry.classesDefinedIn @records
    for name in SourceEditsRegistry.classesDefinedIn(records) when SourceVault.isMadeHere(name) and name not in mine
      Class.forgetMadeAtRunTime name
    return

  # THE PAGE AS IT BOOTED, which a replay starts from: the records reproduce a session's members from
  # boot (above), so a world-snapshot load first returns every class's meta-object to its boot record.
  # Each member whose source, comment or category differs from the one the class's source text at boot
  # gives (Class.bootRecord, Class.membersAwayFrom) gets all three back through the meta-object's own
  # two edits, which keep every prototype a function of the stores -- so the members come back as
  # boot made them (_returnMember); then the class's own comment and category list, each where it is
  # away (_returnClassNotes). What the page edited is read from the STORES, never from a registry: a
  # world's registry lists the edits made under it, while the prototypes are the page's, and a world
  # built on an edited page (the harness's resetWorld) starts with none. No class made at run time
  # stands in the page as it booted: one the loaded world defines (a definition among `records`, the
  # records of the world being loaded) has its defining text as its boot (Class.makeAtRunTime) and
  # goes back to the class it was made as, with no member, for the replay to give it its edits
  # again; every other is FORGOTTEN first (classesMadeHereNotDefinedIn, Class.forgetMadeAtRunTime)
  # -- the load's teardown has destroyed every widget, so no instance of one stands, and its confirm
  # said so (whatALoadDoesToThisPagesCode). A class the vault holds no source text for (one the
  # meta-system's constructor alone made, from a text of its own: a test's class) has no boot and is
  # left as it is. An edit that cannot be
  # returned is logged and left, as a record that cannot be replayed is: the load has already torn the
  # desktop down, so nothing here throws past it, and the load tells the user how many members still
  # run as the page edited them once the replay is done (pageMembersStillRunning,
  # WorldWdgt.loadWorldSnapshot). Answers {returned, unreturned}: how many edits it returned (a member,
  # a class's comment, a class's category list: one each), and each member it left, with the source it
  # was left running (undefined for a member the page removed -- read by own-ness, so a removed member
  # that shares a name with one of Object.prototype's is too) and its comment and category ("" for
  # none), so it can be recorded as the record a session's edit of it would be
  # (recordMembersStillRunning); 0 and none where this build has no meta-system (canReplaySourceEdits).
  @returnThePageToBootSources: (records) ->
    Class.forgetMadeAtRunTime name for name in SourceEditsRegistry.classesMadeHereNotDefinedIn records
    returned = 0
    unreturned = []
    for metaObject in SourceEditsRegistry._metaObjectsInBootOrder()
      boot = metaObject.bootRecord()
      continue unless boot?
      for memberName in Class.membersAwayFrom metaObject, boot
        try
          SourceEditsRegistry._returnMember metaObject, memberName, boot
          returned++
        catch error
          unreturned.push
            metaObject: metaObject
            memberName: memberName
            source: metaObject.nonStaticPropertiesSources[memberName]
            comment: metaObject.commentOf memberName
            category: metaObject.categoryOf memberName
          console?.log "world snapshot: " + metaObject.name + "." + memberName + " could not be returned to its source at boot: " + (error?.message ? textOfThrownValue error)
      try
        returned += SourceEditsRegistry._returnClassNotes metaObject, boot
      catch error
        console?.log "world snapshot: " + metaObject.name + "'s comment or category list could not be returned to boot: " + (error?.message ? textOfThrownValue error)
    {returned, unreturned}

  # One member of `metaObject` given back as `boot`, its boot record, holds it: its source, its
  # comment and its category (each "" where boot has none, which clears the page's), or removed where
  # boot has no such member. A member whose notes alone are away is recompiled with them: an edit is
  # the one path that writes a member's notes.
  @_returnMember: (metaObject, memberName, boot) ->
    if memberName of boot.nonStaticPropertiesSources
      metaObject.applyMemberEdit memberName, boot.nonStaticPropertiesSources[memberName],
        comment: boot.nonStaticPropertiesComments[memberName] ? ""
        category: boot.nonStaticPropertiesCategories[memberName] ? ""
    else
      metaObject.removeMember memberName
    return

  # `metaObject`'s class's own comment and category list given back as `boot`, its boot record,
  # holds them, each only where it is away (Class.classNotesAwayFrom): how many of the two it gave
  # back.
  @_returnClassNotes: (metaObject, boot) ->
    away = Class.classNotesAwayFrom metaObject, boot
    metaObject.setClassComment boot.classComment if "classComment" in away
    metaObject.setCategories boot.categoryNames if "categoryNames" in away
    away.length

  # Which members returnThePageToBootSources LEFT (`unreturned`) the loaded world still runs as the PAGE
  # edited them -- read after the replay, which can have given one of them the file's own version: each
  # that still holds the source it was left running, unless this registry's last record of it (the file's)
  # says the same, which makes it the file's code, not the page's. Counted rather than predicted.
  pageMembersStillRunning: (unreturned) ->
    (each for each in unreturned when each.metaObject.nonStaticPropertiesSources[each.memberName] is each.source and !@_lastRecordSays each)

  # Does my last record of `each`'s member leave it as `each` holds it -- its source, or removed?
  _lastRecordSays: (each) ->
    last = undefined
    for record in @records when record.scope is "class" and record.propertyName is each.memberName and
        record.className is each.metaObject.name
      last = record
    return false unless last?
    if each.source? then last.deleted isnt true and last.source is each.source else last.deleted is true

  # RECORD, after a load's replay, each page member the load could not return to boot that the loaded world
  # still runs as the page edited it (pageMembersStillRunning): the loaded world runs it, so its registry --
  # what a save of it writes -- says so, as the session's own edit of it would have (the same record), its
  # comment and category with its source ("" for none, which a replay sets as it sets a text), and a save of
  # the loaded world reloads into the same member. Answers how many it recorded: the load's notice counts
  # them.
  recordMembersStillRunning: (unreturned) ->
    stillRunning = @pageMembersStillRunning unreturned
    for each in stillRunning
      record = {scope: "class", className: each.metaObject.name, propertyName: each.memberName}
      if each.source?
        Object.assign record, source: each.source, comment: each.comment, category: each.category
      else
        record.deleted = true
      @records.push record
    stillRunning.length

  # How many edits returnThePageToBootSources would return for a load of a world whose records are
  # `records`, changing nothing -- members, and a class's own comment and category list
  # (Class.editsAwayFromBoot) -- of every class but the ones made here that the load forgets, whose
  # edits go with them (classesMadeHereNotDefinedIn): a load's confirm says so before it replaces
  # anything (whatALoadDoesToThisPagesCode).
  @editsAwayFromBootCount: (records) ->
    forgotten = SourceEditsRegistry.classesMadeHereNotDefinedIn records
    count = 0
    count += metaObject.editsAwayFromBoot().length for metaObject in SourceEditsRegistry._metaObjectsInBootOrder() when metaObject.name not in forgotten
    count

  # WHAT A LOAD OF A WORLD WHOSE RECORDS ARE `records` DOES TO THIS PAGE'S CODE beyond replacing its
  # desktop, as the load's confirm says it before it replaces anything (WorldWdgt.loadWorldSnapshot):
  # the class edits it returns to how they stood at boot (editsAwayFromBootCount), and the classes made
  # here that it forgets (classesMadeHereNotDefinedIn) -- ", returns 2 class edits to how they stood at
  # boot, forgets 1 class made in this page", each clause only where its count is not 0, "" where both
  # are. A query.
  @whatALoadDoesToThisPagesCode: (records) ->
    edited = SourceEditsRegistry.editsAwayFromBootCount records
    forgotten = SourceEditsRegistry.classesMadeHereNotDefinedIn(records).length
    (if edited is 1 then ", returns 1 class edit to how it stood at boot" else "") +
      (if edited > 1 then ", returns " + edited + " class edits to how they stood at boot" else "") +
      (if forgotten is 1 then ", forgets 1 class made in this page" else "") +
      (if forgotten > 1 then ", forgets " + forgotten + " classes made in this page" else "")

  # WHAT A LOAD DID NOT DO TO THIS PAGE'S CODE, as the load's notice says it once the rest is restored
  # (WorldWdgt.loadWorldSnapshot, its step 2b): from the two counts of it -- the class-level records
  # its replay did not apply (`unreplayedCount`), and the members of this page the loaded world still
  # runs as the page edited them (`stillEditedCount`) -- each line only where its count is not 0, or
  # undefined where both are 0. The words of what a load does to the page's code have this one home,
  # its confirm's beside them (whatALoadDoesToThisPagesCode). Pure: the load decides when it is said.
  @whatALoadDidNotDoToThisPagesCode: (unreplayedCount, stillEditedCount) ->
    return undefined unless unreplayedCount > 0 or stillEditedCount > 0
    plural = (n) -> if n is 1 then "" else "s"
    (if unreplayedCount > 0 then "This build cannot re-apply the " + unreplayedCount + " class-level source edit" + plural(unreplayedCount) + " this file carries.\n" else "") +
      (if stillEditedCount is 1 then "The loaded world still runs 1 edited class member of this page: it did not return to its source at boot.\n" else "") +
      (if stillEditedCount > 1 then "The loaded world still runs " + stillEditedCount + " edited class members of this page: they did not return to their source at boot.\n" else "")

  # Every class's meta-object -- none where this build has no meta-system.
  @_metaObjectsInBootOrder: ->
    return [] unless SourceEditsRegistry.canReplaySourceEdits()
    (eachClass.class for eachClass in allClassFunctions() when eachClass.class?)

  # replay the CLASS-scope records IN ORDER against the live prototypes, each by its kind
  # (_applyClassRecord): an edit re-runs Class.applyMemberEdit, a removal (deleted: true)
  # Class.removeMember — the same choke points ClassMemberRef's live steps use, so the replay
  # compiles exactly what the session compiled (incl. the super rewrite) — a class's comment and
  # category list their two verbs, a category's rename Class.renameCategory, which compiles
  # nothing, and a class's definition holds by the class the load made before anything changed
  # (_holdsToItsDefinition). Called by loadWorldSnapshot BEFORE deserialization, so a restored
  # shell already sees the edited methods. Instance-scope edits are NOT replayed
  # here — they ride the normal {"$src"} path on their own widget. A class edit the meta-object
  # refuses (a source that no longer compiles -- the class changed, a typo --, a note it does not
  # take, a rename of a category the class lacks, or to one it has, or a definition its class does
  # not stand as) is logged, not fatal, and counted by the load as one it did not apply.
  # Answers how many records it applied: the load tells the world its code changed when any did
  # (WorldWdgt.noteCodeChanged), as an inspector's edit of a class's member does.
  replayClassEdits: ->
    return 0 unless SourceEditsRegistry.canReplaySourceEdits()
    applied = 0
    for r in @records when r.scope is "class"
      metaObject = classNamed(r.className)?.class
      continue unless metaObject?
      try
        SourceEditsRegistry._applyClassRecord metaObject, r
        applied++
      catch error
        console?.log "world snapshot: class-scope source edit " + SourceEditsRegistry._whatItEdits(r) + " could not be replayed: " + (error?.message ? textOfThrownValue error)
    applied

  # One class record applied to `metaObject` by its kind (_isAClassRecordsBody): the class's
  # definition, which applies by holding (_holdsToItsDefinition: the load made the class before
  # anything changed, or found it made), the class's comment, its category list, a rename of one of
  # its categories, a member's removal, or a member's edit with the comment and category it carries
  # (one it does not carry is undefined, which keeps the member's).
  @_applyClassRecord: (metaObject, r) ->
    if r.defines? then SourceEditsRegistry._holdsToItsDefinition r
    else if r.classComment? then metaObject.setClassComment r.classComment
    else if r.categories? then metaObject.setCategories r.categories
    else if r.renamesCategory? then metaObject.renameCategory r.renamesCategory, r.to
    else if r.deleted then metaObject.removeMember r.propertyName
    else metaObject.applyMemberEdit r.propertyName, r.source, comment: r.comment, category: r.category
    return

  # A class's definition replayed (_applyClassRecord): it holds where the page's class of its name
  # stands made here from exactly its text in its package (_standsAsDefined), and is refused, thrown,
  # otherwise -- a
  # record the replay does not apply, counted as any other.
  @_holdsToItsDefinition: (r) ->
    throw new Error r.className + " does not stand as made from " + JSON.stringify(r.defines.source) + " in " + JSON.stringify(r.defines.part)  unless SourceEditsRegistry._standsAsDefined r
    return

  # What a class record edits, as a log line names it: `<class>.<member>`, the class's comment, the
  # category a rename renames, the class's definition, or the class's category list.
  @_whatItEdits: (r) ->
    if r.propertyName? then r.className + "." + r.propertyName
    else if r.classComment? then r.className + "'s comment"
    else if r.renamesCategory? then r.className + "'s category " + r.renamesCategory
    else if r.defines? then r.className + "'s definition"
    else r.className + "'s category list"

  # rebuild a registry from the records embedded in a loaded snapshot.
  @fromRecords: (records) ->
    registry = new SourceEditsRegistry
    registry.records = (records or []).slice()
    registry
