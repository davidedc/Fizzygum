# Shared behaviour of the three alignment buttons (left / center / right). I
# have TWO kinds of subject, tried in this order: the style the focus hands over,
# when it aligns itself directly (my verb, the direct method: a text, a sheet's
# selected cell), else the layout spec of the focus's grab root, when that root
# is an active vertical-stack element (a widget dropped into a document), whose
# widget I align in its stack by the widget's own call (Widget.alignInStack, a
# program's call too). Each subject is acted on by its own method, and I
# have something to act on exactly while one of the two is there
# (_subjectOfferingMyVerb). Subclasses supply the direct method's name (verb)
# and the alignment they set (and the icon + tooltip via the base). A button shows active while the style it aligns directly has
# its alignment (the family's mirror of the edited text); the layout-spec
# subject is not mirrored. Both
# subjects come from the world's editable focus within the window the button
# works for (WorldWdgt.editableEditorFocus, asked with ToolbarWdgt.hostWindowOf):
# content in view mode hands over neither, and neither does a widget outside
# the window the button's toolbar is docked on -- the button has nothing to act
# on there. A floating toolbar works for the person, so its buttons align the
# focus wherever it is.

class AlignButtonWdgt extends EditorContentPropertyChangerButtonWdgt

  # verb (the family's): my DIRECT method, which a style that aligns itself offers, e.g. "alignLeft"
  horizontalAlignmentName: undefined  # e.g. "LEFT": the AlignmentSpecHorizontal my direct method sets, and the name a stack element is aligned by

  # ACTIVE while the style I would align directly already has my alignment
  isActiveTool: ->
    subject = @_styleSubject()
    @_offersMyVerb(subject) and subject.horizontalAlignment is AlignmentSpecHorizontal[@horizontalAlignmentName]

  # MY SUBJECT: the style I am handed, when it aligns itself directly (the family's answer), else the
  # layout spec my alignment is set on (_activeStackSpecOfMyFocus)
  _subjectOfferingMyVerb: ->
    super() ? @_activeStackSpecOfMyFocus()

  # The layout spec of the editable focus's grab root, when that root is an active vertical-stack
  # element, else undefined: the same focus my handed style comes from, within the window I work for.
  _activeStackSpecOfMyFocus: ->
    spec = world.editableEditorFocus(ToolbarWdgt.hostWindowOf @)?.findRootForGrab()?.layoutSpec
    if spec?.isStackElementActive?() then spec else undefined

  # each subject by its own call: a style aligns itself (my verb), and the widget a stack element's layout
  # spec stands for is aligned in its stack by its own call, a program's too (Widget.alignInStack)
  _actOn: (subject) ->
    if @_offersMyVerb subject
      subject[@verb]()
    else
      subject.element.alignInStack @horizontalAlignmentName
    return
