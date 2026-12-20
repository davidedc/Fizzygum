# ONE PACKAGE: the part of this artifact named `name` (a part of buildSystem/parts.json, as the page's
# manifest names it: PartsRegistry.partNames). A row of the packages' list (ObjectListWdgt.
# _packagesOfMySubject), and the subject of the inspector chosen there, once my part is in
# (partsNeededToShowMe: a lazy part not loaded yet is loaded by that choice), which offers one view,
# "Classes" (InspectorWdgt._views asks what I answer: namesPackage), an object list of the prototypes of
# the classes of mine the page defines, by name (namesOfMyClasses, ObjectListWdgt._classesOfMySubject).
# I am a VALUE, as MemberRef is: my one field is never written after
# construction, and a copy and a save of an inspector on me carry me as an ordinary object of my class.
# A list of packages makes a fresh one of me at each read, so two of me naming one part are one subject
# (sameSubjectAs).
#   My STEP adds a class to my package, a person's gesture: a class with no superclass, or a subclass of
# a class, made at run time from its one-line text (Class.makeAtRunTime), recorded, told once, the class
# answered (addClassNamed). Its other half REMOVES a class made so, from whichever package it stands in -- a
# package's Classes list and a class's Subclasses list both reach it with the class alone -- once
# nothing stands on it: no instance of it, no subclass of it, no other class's code naming it
# (whyClassCannotBeRemoved, the one statement a list's band and the step share); the class told it is
# being removed (a tool class hands its holders the tool it was made from), the mark the hand keeps for
# hovers of it let go, every tool on it destroyed, the class forgotten, its records with it, told once
# (removeClass).
class PackageRef

  # my part's name, as the manifest names it ("meta-tools")
  name: undefined

  # THE PARTS A PACKAGE SAVED IN A FILE NEEDS IN BEFORE IT IS RESTORED, read off its RECORD (`props`: my
  # fields as the file writes them, my part's name a string among them): my own part, as
  # partsNeededToShowMe answers for a package standing. Asked by the file doors' pre-scan of what a
  # file needs (Deserializer._partNamesIn, through loadWhatItNeeds), which loads it before the restore,
  # so a browser restored on me stands on me loaded and my Classes list reads my part's sources. A
  # record whose name is no string names none.
  @partsNeededByARecord: (props) ->
    if typeof props?.name is "string" then [props.name] else []

  #: initialization

  # The part's name is my identity, my one positional parameter.
  constructor: (@name) ->

  #: printing

  # what an inspector titles me, how a list's row reads me, and how a browser's trail names my step
  # (Utils.colloquialNameOf asks): my part's name, as DATA, never re-cased ("meta-tools")
  colloquialName: -> @name

  #: comparing

  # Do I name the same part as `other`? I ask `other` the question of my own kind (namesPackage), never
  # its type, and only my kind answers it, so no other value that holds a `name` is ever the same
  # subject as I am -- asked of a value alone (InspectorWdgt.isAValueOfTheTool): my class's prototype
  # answers it too, and is a class, no package. Asked by an inspector (InspectorWdgt.showsSubject) and
  # by a list finding a row's value again in a fresh read (ObjectListWdgt._objectOfRow).
  sameSubjectAs: (other) ->
    InspectorWdgt.isAValueOfTheTool(other) and other.namesPackage?(@name) is true

  # Do I name the part `name`? What a value of my kind answers, asked by sameSubjectAs of the other
  # value, and, by its presence, by an inspector of its subject to offer it the Classes view
  # (InspectorWdgt._views).
  namesPackage: (name) ->
    name is @name

  #: loading

  # THE PARTS THAT MUST BE IN BEFORE I AM SHOWN: my own part, since the list of my classes reads the
  # source vault, which holds no source of a lazy part not loaded yet (ObjectListWdgt._classesOfMySubject).
  # Asked by the packages list as my row is chosen, which chooses me once they are in
  # (ObjectListWdgt.chooseRow, decision D15: a package not loaded yet is listed, and its choice loads it).
  partsNeededToShowMe: -> [@name]

  #: listing

  # THE NAMES OF MY CLASSES, sorted: each class whose source the source vault tags with my part and
  # which this page defines as a class (SourceVault.namesForPart, kept where boot's name lookup answers a
  # class's prototype: isAClassPrototype, so neither the meta-system's own Class nor a source not compiled
  # yet is one), and each class the build's manifest names for my part that the page does not define yet
  # (PartsRegistry.classNamesOfPart: a lazy part's, not loaded), so a class is named before my part is
  # in. The ONE statement of my classes: my list of classes shows the ones defined
  # (ObjectListWdgt._classesOfMySubject), and the code browser's find reads them all
  # (PackagesRef.classesIn), its walk loading my part first. A query.
  namesOfMyClasses: ->
    defined = (each for each in SourceVault.namesForPart(@name) when isAClassPrototype classNamed(each)?.prototype)
    notYet = (each for each in world.parts.classNamesOfPart(@name) when !classNamed(each)?)
    defined.concat(notYet).sort()

  #: class editing

  # MY STEP, ONE of a person's gestures: A CLASS NAMED `name` MADE IN MY PACKAGE -- a class with no
  # superclass, or, where opts.extending is a class, a subclass of it -- from its defining text
  # (SourceEditsRegistry.definingText), by the meta-system's make (Class.makeAtRunTime: the boot's
  # own path for one class, my part its package), its ONE record where a world snapshot needs it
  # (SourceEditsRegistry.recordClassDefinition) and ONE notification (WorldWdgt.noteCodeChanged,
  # which every widget hears, every list of classes and of subclasses among them:
  # ObjectListWdgt._codeChangedNoSettle). ANSWERS THE CLASS IT MADE, so a script holds it at once.
  # Refused, a name that can be no new class's (_whyANewClassCannotBeNamed): a Refusal thrown, which a
  # list's gesture says beside the hand (Refusal.saidBy) and a script catches, the step having
  # changed nothing, recorded nothing and told no one.
  # scripting API
  addClassNamed: (name, opts = {}) ->
    Refusal.throwIfAny PackageRef._whyANewClassCannotBeNamed name
    source = SourceEditsRegistry.definingText name, opts.extending?.name
    madeClass = Class.makeAtRunTime source, @name
    world?.sourceEditsRegistry?.recordClassDefinition? madeClass.prototype, source, @name
    world.noteCodeChanged()
    madeClass

  # WHY NO NEW CLASS CAN BE NAMED `name`, a name a person gave, in words placed for a bubble, or
  # undefined where one can: no class's name (SourceEditsRegistry.isAClassName: a capital letter, then
  # letters and digits -- which every reserved word fails, each opening lower-case), or a name taken
  # (SourceEditsRegistry.nameIsTaken), said as what takes it: a CLASS (isTakenByAClass: a class the
  # page has, a class of the build's partition -- one a part this build ships can provide, one of a
  # part it does not ship, whose name core's existence guards test (`if Automator?`) --, a text the
  # source vault holds), or any other name the page holds under it (a browser's global, `Audio`). The
  # two rules the meta-system's make asks too (Class._whatAClassMadeHereIs), asked before it is, so its
  # refusal and mine cannot disagree, the name quoted, as a message that starts with a member's name
  # quotes it (MemberRef.whyNameCannotBeTaken says why: a pop-up capitalises its first
  # character). The one statement of the rule a new class's name meets, which my step and the name it
  # offers ask (addClassNamed, aNameANewClassCanTake). A query.
  @_whyANewClassCannotBeNamed: (name) ->
    if !SourceEditsRegistry.isAClassName name
      '"' + name + '" is no class\nname: a class\'s name\nopens with a capital\nletter, then letters\nand digits'
    else if SourceEditsRegistry.isTakenByAClass name
      '"' + name + '" is a\nclass already'
    else if SourceEditsRegistry.nameIsTaken name
      '"' + name + '" is a name\nof the page already'

  # A NAME A NEW CLASS CAN TAKE, the one an Add offers (ObjectListWdgt.addClassPopout): the first of
  # NewClass1, NewClass2, … that no rule refuses (_whyANewClassCannotBeNamed), so a second Add offers
  # the next one free, and the name offered is never one the Add would refuse. A query.
  @aNameANewClassCanTake: ->
    n = 1
    n++  while PackageRef._whyANewClassCannotBeNamed("NewClass" + n)?
    "NewClass" + n

  # WHY THE CLASS `klass` CANNOT BE REMOVED, in words placed for a tooltip and a bubble, or undefined
  # where my step would remove it (removeClass): the ONE statement a list's verbs band and the step ask,
  # so a Remove stands enabled exactly where its press acts. Cheap enough for every reflect of a band: it
  # walks no world. The first reason that holds, each naming what blocks:
  #   - no class of this page (gone, or another class made under its name since);
  #   - not made here (SourceVault.isMadeHere): the build ships it, or no step of a person's made it (a
  #     class the meta-system's constructor alone made, a test's) -- only a class added here goes;
  #   - an instance of it standing anywhere -- the desktop, the bin, the shelf, the hand, held by nothing,
  #     a mark whose stroke is open -- where its instances register (registerThisInstance: a widget class's,
  #     its instances set holding its subclasses' too), the mark the hand keeps for hovers not counted
  #     (_instancesStanding: my step lets that one go); one whose instances do not register is asked at the
  #     press instead (_whyItCannotBeRemovedAtThePress), since only a walk of the world can tell;
  #   - a subclass of it (ObjectListWdgt.subclassesOf, the Subclasses list's own derivation);
  #   - another class's code as it RUNS naming it, the build's or an edit's -- as an identifier, or as a
  #     string that is its name whole, never a word of a label (Class.aClassWhoseCurrentCodeNames: a
  #     removal leaves no live reference naming a class gone) --, the first class found named.
  @whyClassCannotBeRemoved: (klass) ->
    name = klass?.name
    return String(name ? "it") + " is no class\nof this page"  unless typeof klass is "function" and classNamed(name) is klass
    unless SourceVault.isMadeHere name
      return (if SourceVault.get(name)? then "the build ships " + name else name + " was not added here") + ":\nonly a class added here\ncan be removed"
    if klass.prototype.registerThisInstance? and (standing = PackageRef._instancesStanding klass) > 0
      return PackageRef._hasInstancesWords name, standing
    subclass = ObjectListWdgt.subclassesOf(klass.prototype)[0]
    return subclass.constructor.name + " is a subclass of " + name + ":\nonly a class with no\nsubclass can be removed"  if subclass?
    namer = Class.aClassWhoseCurrentCodeNames name
    return namer.name + "'s code names " + name + ":\nonly a class no other\nclass's code names\ncan be removed"  if namer?
    undefined

  # HOW MANY INSTANCES OF `klass`, a class whose instances register, STAND IN THE WAY OF ITS REMOVAL: every one
  # registered (its subclasses' too) but the mark the hand keeps for hovers, where it keeps one of `klass`
  # (ActivePointerWdgt.keepsAHoverMarkOf), which is no person's work and which my step lets go (removeClass). A
  # mark whose stroke is open counts: a removal waits for its stroke to end.
  @_instancesStanding: (klass) ->
    klass.instances.size - (if world.hand.keepsAHoverMarkOf klass then 1 else 0)

  # the words of a class `name` with `count` instances, which no Remove takes
  @_hasInstancesWords: (name, count) ->
    name + " has " + count + (if count is 1 then " instance" else " instances") + ":\nonly a class with none\ncan be removed"

  # WHY `klass` CANNOT BE REMOVED AT THE PRESS of a Remove: the band's reasons (whyClassCannotBeRemoved),
  # then, for a class whose instances do not register -- a class with no superclass, what a package's
  # Add makes; a subclass of a class that is no widget's -- the objects of it a SAVE of this world would write
  # (_objectsOfItASaveHolds): an object of a forgotten class standing where a save walks would make every
  # later save of the world refuse it. That walk is the world's whole, too dear for a band's every
  # reflect, so it is asked here alone. A world that cannot be saved as it stands cannot tell, and the
  # class stays.
  @_whyItCannotBeRemovedAtThePress: (klass) ->
    reason = PackageRef.whyClassCannotBeRemoved klass
    return reason  if reason? or klass.prototype.registerThisInstance?
    try
      count = PackageRef._objectsOfItASaveHolds klass
    catch
      return "whether this world holds\nan object of " + klass.name + "\ncannot be told: it cannot\nbe saved as it stands"
    PackageRef._hasInstancesWords klass.name, count  if count > 0

  # HOW MANY OBJECTS OF `klass` A SAVE OF THIS WORLD WRITES (WorldWdgt.serializeWorldSnapshot: the one walk
  # a save makes, of the desktop, the bin, the shelf and the app windows, and of every object their
  # widgets hold where a save carries it): a record of its class for each, and its app singleton, which a
  # save writes as its key wherever it is held ("app:<name>", Deserializer.wellKnownKeysIn), one object
  # however many hold it. The class and its prototype, which a save writes by their class keys (a tool
  # on the class holds them), are no objects of it. Throws where the world cannot be saved as it stands.
  @_objectsOfItASaveHolds: (klass) ->
    envelope = JSON.parse world.serializeWorldSnapshot()
    records = (each for each in envelope.objects when each?.class is klass.name)
    singletons = (key for key in Deserializer.wellKnownKeysIn(envelope) when WellKnownObjects.appNameInAppKey(key) is klass.name)
    records.length + (if singletons.length > 0 then 1 else 0)

  # THE OTHER HALF OF MY STEP, ONE of a person's gestures: THE CLASS `klass`, made here, REMOVED, as if
  # it had never been made -- from whichever list a person presses its Remove in, a package's Classes or
  # a class's Subclasses: the class alone says what goes (a tool cell's "Remove this tool" and a program
  # remove it here too). In this order: refused, a Refusal thrown (said beside the hand by the list's
  # gesture, Refusal.saidBy; caught by a script), where it cannot be removed
  # (_whyItCannotBeRemovedAtThePress); the class told it is being removed, where it answers that
  # (beforeBeingRemoved, a capability asked of the class, never a class of another part named: a tool class
  # answers it, every holder of it then holding the tool it was made from, MarkWdgt.beforeBeingRemoved),
  # while it still answers its name and its superclass; the mark the hand keeps for hovers of it let go
  # (ActivePointerWdgt.letGoTheHoverMarkOf: the one instance of it the refusal does not count), so none of
  # it stands once it is forgotten, and the next hover finds no tool of it in reach and makes no mark of it;
  # every tool standing on it DESTROYED (InspectorBrowserWdgt.destroyEveryToolOn), while the class still
  # answers what their teardown reads,
  # each in its own settle, none open at a press; the class forgotten by the one forget
  # (Class.forgetMadeAtRunTime: its global, its text in the source vault, its line count, an app
  # singleton kept for it, and every record of it the world's registry holds, so no save carries it
  # and no replay makes it); and ONE
  # notification (WorldWdgt.noteCodeChanged, which every widget hears: each list that listed the class
  # reads its rows again, ObjectListWdgt._followTheCodeNoSettle). Nothing asks to confirm: the three
  # guards are the safety, and the methods a person wrote in the class go with it. Answers nothing, nothing being
  # made; a step refused removes nothing, records nothing and tells no one.
  # scripting API
  @removeClass: (klass) ->
    Refusal.throwIfAny PackageRef._whyItCannotBeRemovedAtThePress klass
    klass.beforeBeingRemoved?()
    world.hand.letGoTheHoverMarkOf klass
    InspectorBrowserWdgt.destroyEveryToolOn klass
    Class.forgetMadeAtRunTime klass.name
    world.noteCodeChanged()
    return
