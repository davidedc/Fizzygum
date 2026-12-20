# THE PACKAGES: every PART this artifact ships (PartsRegistry.partNames), as one subject. An inspector
# on me offers one view, "Packages" (InspectorWdgt._views asks what I answer: namesThePackages), an
# object list of a PackageRef per part, by name (ObjectListWdgt._packagesOfMySubject). I am a VALUE,
# as MemberRef is: I have no field, so I am immutable, and a copy and a save of an inspector on me
# carry me as an ordinary object of my class. Every one of me names the same thing, so any two of me
# are one subject (sameSubjectAs). My class answers what the packages' code holds, by data: the classes
# a package holds (classesIn), a class's members (membersOf), and what a name names in code (codeNamed) --
# the queries a browser's find, a code text's Find in code and a program all ask.
class PackagesRef

  #: printing

  # what an inspector titles me, and how a browser's trail names my step (Utils.colloquialNameOf asks):
  # the word the one view I offer is titled by
  colloquialName: -> "Packages"

  #: comparing

  # Do I name the same thing as `other`? Two of me made at two reads are two objects and one subject,
  # so an inspector showing one of me shows the other (InspectorWdgt.showsSubject), and a list holding
  # one of me finds it again in a fresh read (ObjectListWdgt._objectOfRow). I ask `other` the question
  # of my own kind (namesThePackages), never its type, and only my kind answers it, so no other value
  # is ever the same subject as I am -- asked of a value alone (InspectorWdgt.isAValueOfTheTool): my
  # class's prototype answers it too, and is a class, no packages.
  sameSubjectAs: (other) ->
    InspectorWdgt.isAValueOfTheTool(other) and other.namesThePackages?() is true

  # Do I name the packages? I do: what a value of my kind answers, asked by sameSubjectAs of the other
  # value, and by an inspector of its subject to offer it the Packages view (InspectorWdgt._views).
  namesThePackages: -> true

  # THE CLASSES `packages` HOLD (part names), each {className, packageName}, sorted by the class's name:
  # every class each package holds, a lazy part's that the page does not define yet among them
  # (PackageRef.namesOfMyClasses: the build's manifest names those), so a find names a class before its
  # part is in. Asked by a browser's find (InspectorBrowserWdgt._foundAmongClasses), its walk to a class's
  # category (standOnTheCategory) and by what a name names in code (codeNamed). A query.
  @classesIn: (packages) ->
    classes = []
    for packageName in packages
      classes = classes.concat ({className, packageName} for className in (new PackageRef packageName).namesOfMyClasses())
    classes.sort (a, b) -> if a.className < b.className then -1 else if a.className > b.className then 1 else 0

  # THE MEMBERS OF `classes` (each {className, packageName}), each {className, packageName, memberName},
  # in the classes' order, then each class's members' (sorted): of each class this page defines (a lazy
  # part's not loaded yet has no members to name), the names a fresh list of every member of it shows
  # (MemberListWdgt.namesAFreshListShows) -- with Inherited on, every member its chain holds up to the line
  # a class of it draws (a tool's, to MarkWdgt's), or, with opts.ownOnly, only those the class declares.
  # What a browser's find matches a typed name against (InspectorBrowserWdgt._membersNamed) and what code
  # names a whole one (codeNamed). A query.
  @membersOf: (classes, opts = {}) ->
    members = []
    for each in classes when isAClassPrototype classNamed(each.className)?.prototype
      names = MemberListWdgt.namesAFreshListShows classNamed(each.className).prototype, inherited: !opts.ownOnly
      members = members.concat ({className: each.className, packageName: each.packageName, memberName} for memberName in names)
    members

  # WHAT `text` NAMES IN CODE, read as code writes a name (TextWdgt.nameReadInCode): each thing named
  # {className, packageName}, and memberName for a member, among every class every package of this
  # artifact holds (classesIn), matched WHOLE and IN ITS CASE: a name in code is already whole, so
  # neither a beginning of names nor another case is what it means (a browser's typed find sets both
  # aside, for a name typed a letter at a time). "Class.member": that class's members of that name, as
  # its list of every member shows them with Inherited on -- one at most. One name with no "@": the class
  # of that name where there is one, and nothing else, so what is named never mixes a class with members,
  # and a found thing's words read again name it alone; else, as with an "@" (a member of what the code
  # runs against, never a class), the members of that name the classes DECLARE, each class's own
  # (membersOf, opts.ownOnly), in the classes' order. A text that is no name as code writes one (two
  # words, an expression, no text at all) is a program's mistake: an Error, no refusal. Asked by a code
  # text's Find in code (InspectorBrowserWdgt.findInCode), which opens what it names, and by a program,
  # which reads it. A query.
  # scripting API
  @codeNamed: (text) ->
    unless typeof text is "string"
      throw new Error "codeNamed: a name in code is read from a text, not #{text}"
    reading = TextWdgt.nameReadInCode text
    unless reading?
      throw new Error "codeNamed: \"#{text}\" is no name as code writes one -- a name, \"@name\" or \"Class.member\""
    classes = PackagesRef.classesIn world.parts.partNames()
    if reading.className?
      ofTheClass = PackagesRef._entriesNamedInCase reading.className, classes, "className"
      return PackagesRef._entriesNamedInCase reading.name, PackagesRef.membersOf(ofTheClass), "memberName"
    unless reading.memberOnly
      theClass = PackagesRef._entriesNamedInCase reading.name, classes, "className"
      return theClass  if theClass.length > 0
    PackagesRef._entriesNamedInCase reading.name, PackagesRef.membersOf(classes, ownOnly: true), "memberName"

  # THE ENTRIES WHOSE NAME IS `text`, IN ITS CASE, each read by its field `key` (its class's or its
  # member's name), in their order: what code names matches a whole name (codeNamed), where a browser's
  # typed find sets case aside (InspectorBrowserWdgt._entriesNamedExactly). A query.
  @_entriesNamedInCase: (text, entries, key) ->
    (each for each in entries when each[key] is text)
