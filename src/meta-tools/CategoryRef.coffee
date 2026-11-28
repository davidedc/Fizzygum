# ONE METHOD CATEGORY OF ONE CLASS: the category `name` of the class whose prototype is `holder` (its
# record's categories, Class.categories: docs/architecture/method-categories.md), or, with no name,
# "all" of that class's members. A row of a class's Categories list (ObjectListWdgt.
# _categoriesOfMySubject: "all" first, then the class's categories in order), and the subject of the
# inspector chosen there, which offers one view, the members of my holder's class (InspectorWdgt._views
# asks what I answer: namesCategory). I am a VALUE, as MemberRef is: my two fields are never written
# after construction, though `holder` is a live object; a class's prototype is a well-known object to a
# copy and a save, which share it and name it by its class, so a copy and a save of an inspector on me
# carry me as an ordinary object of my class, and "all" (no name) is the absence JSON drops and my
# class's default gives back. A list of categories makes a fresh one of me at each read, so two of me
# naming one category of one class are one subject (sameSubjectAs).
class CategoryRef

  # the prototype of the class whose category I am: a live object, read where it is
  holder: undefined
  # my category's name, as the class's record keeps it, or undefined for "all": every member of the class
  name: undefined

  #: initialization

  # The class's prototype and the category's name are my identity, my two positional parameters; "all"
  # is made with the prototype alone.
  constructor: (@holder, @name) ->

  #: printing

  # what an inspector titles me, how a list's row reads me, and how a browser's trail names my step
  # (Utils.colloquialNameOf asks): my category's name, as DATA, never re-cased ("choosing"), or "all"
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
