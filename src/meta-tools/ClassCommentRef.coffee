# THE COMMENT OF ONE CLASS: the comment the record of the class whose prototype is `holder` keeps above
# its `class` line (Class.classComment: docs/architecture/method-categories.md §3), as one subject. I
# am a VALUE, as MemberRef is: my one field is never written after construction, though `holder` is a
# live object; a class's prototype is a well-known object to a copy and a save, which share it and name
# it by its class, so a copy and a save of what holds me carry me as an ordinary object of my class. Two
# of me made for one class's comment are one subject (sameSubjectAs).
#   I am shown as ONE TEXT, as a member is (editsAsText): an inspector on me is a BODY, which a browser
# stands where its body goes, and its view is a member editor (MemberEditorWdgt) on me, which asks me
# what it asks a member's reference -- my holder (whose members are edited: MemberRef.canEdit), my
# text (shownText) and my Save (save) -- and gets no run rows (MemberRef.codeReceiverOf answers none for
# a class's prototype). A class's column chooses me by its Comment toggle (InspectorWdgt.viewsOfAClass).
class ClassCommentRef

  # the prototype of the class whose comment I am: a live object, read where it is
  holder: undefined

  #: initialization

  # The class's prototype is my identity, my one positional parameter.
  constructor: (@holder) ->

  #: testing

  # I am shown as ONE TEXT, a BODY, as a member is (MemberRef.editsAsText): an inspector whose subject I
  # am shows my editor and no list (InspectorWdgt.showsOneText), and an inspector browser stands that
  # inspector where its body goes (InspectorBrowserWdgt._placeNoSettle).
  editsAsText: -> true

  # What my editor shows of me is a comment's prose, not code (MemberEditorWdgt.showsCoffeeScript): it
  # draws plain, where code's looks would stand every line of it on one note.
  showsCoffeeScript: -> false

  #: printing

  # what an inspector titles me, and how a browser's trail names my step (Utils.colloquialNameOf asks):
  # "Comment", the face of the toggle a class's column offers for its comment (InspectorWdgt._views)
  colloquialName: -> "Comment"

  # What an editor shows of me (MemberEditorWdgt: its build, its reload when I am chosen again, and
  # after a Save): my class's comment as its record keeps it (Class.classComment: the lines above its
  # `class` line, as written, each opening with its `#`, or the text a Save gave it since), "" for none.
  shownText: ->
    @holder.constructor.class.classComment

  #: comparing

  # Do I name the comment of the same class as `other`? I ask `other` the question of my own kind
  # (namesTheCommentOf), never its type, and only my kind answers it, so no other value that holds a
  # `holder` (a category of the same class) is ever the same subject as I am -- asked of a value alone
  # (InspectorWdgt.isAValueOfTheTool): my class's prototype answers it too, and is a class, no comment.
  # Asked by an inspector (InspectorWdgt.showsSubject).
  sameSubjectAs: (other) ->
    InspectorWdgt.isAValueOfTheTool(other) and other.namesTheCommentOf?(@holder) is true

  # Do I name the comment of the class whose prototype is `holder`? What a value of my kind answers,
  # asked by sameSubjectAs of the other value.
  namesTheCommentOf: (holder) ->
    holder is @holder

  #: member editing

  # MY SAVE (MemberEditorWdgt.save, which runs me through Widget._savingTypedCode): `txt` made my class's
  # comment, whole (Class.setClassComment), recorded where a world snapshot needs it
  # (SourceEditsRegistry.recordClassComment: no other record keeps a class's comment), and told once
  # (WorldWdgt.noteCodeChanged), as a Save of a class's member tells. Answers true.
  #   A text that is not lines of comment is REFUSED, as a Save refuses code that does not compile, before
  # anything changes: the refusal reads like a compile error (isCompileError), placed on the FIRST line
  # that is no line of comment (typedLocation: a line and no column, as Widget.refuseCodeAfterAFunction
  # places its own), what the text was saved as named (typedAs), so the person is told beside the hand
  # ("Cannot save this as a comment (line 3): …", Widget._informOfCompileErrorOrRethrow) and the text
  # stays in its editor, still modified, to fix. Each line is judged by the meta-object's own rule
  # (Class.isAComment), so this refusal and setClassComment's, which judges the whole text by it, cannot
  # disagree.
  save: (txt) ->
    at = (k for line, k in txt.split("\n") when !Class.isAComment line)[0]
    if at?
      refusal = new Error "line #{at + 1} of the text is no line of comment",
        cause: new Error "each line of a class's comment is blank or opens with #"
      refusal.isCompileError = true
      refusal.typedLocation = line: at
      refusal.typedAs = "a comment"
      throw refusal
    @holder.constructor.class.setClassComment txt
    world?.sourceEditsRegistry?.recordClassComment? @holder, txt
    world.noteCodeChanged()
    true
