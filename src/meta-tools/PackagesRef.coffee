# THE PACKAGES: every PART this artifact ships (PartsRegistry.partNames), as one subject. An inspector
# on me offers one view, "Packages" (InspectorWdgt._views asks what I answer: namesThePackages), an
# object list of a PackageRef per part, by name (ObjectListWdgt._packagesOfMySubject). I am a VALUE,
# as MemberRef is: I have no field, so I am immutable, and a copy and a save of an inspector on me
# carry me as an ordinary object of my class. Every one of me names the same thing, so any two of me
# are one subject (sameSubjectAs).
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
