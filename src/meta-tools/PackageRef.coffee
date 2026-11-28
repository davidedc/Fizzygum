# ONE PACKAGE: the part of this artifact named `name` (a part of buildSystem/parts.json, as the page's
# manifest names it: PartsRegistry.partNames). A row of the packages' list (ObjectListWdgt.
# _packagesOfMySubject), and the subject of the inspector chosen there, once my part is in
# (partsNeededToShowMe: a lazy part not loaded yet is loaded by that choice), which offers one view,
# "Classes" (InspectorWdgt._views asks what I answer: namesPackage), an object list of the prototypes of
# the classes whose source the source vault tags with my part, by name (ObjectListWdgt.
# _classesOfMySubject). I am a VALUE, as MemberRef is: my one field is never written after
# construction, and a copy and a save of an inspector on me carry me as an ordinary object of my class.
# A list of packages makes a fresh one of me at each read, so two of me naming one part are one subject
# (sameSubjectAs).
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
