# THE UNDO CELL of a toolbar: a press takes back the last step of what an undo acts on (WorldWdgt.undoSubject) --
# the text a live caret edits, else the surface the editor focus stands on while it keeps a step (what was made or
# moved on a slide's page, a plain panel or the desktop; a drawing's paint), else that focus while it keeps one of its
# own (a text's typing) -- within the window my toolbar works for (ToolbarWdgt.hostWindowOf), or wherever while it
# floats.
#   A tool of the editor's property family (EditorContentPropertyChangerButtonWdgt), under the family's contract: my VERB
# is the undo protocol's "undo", which a press calls on my subject; my SUBJECT is what an undo acts on, while its
# CAN-READER (canReader, "canUndo") answers true. So I have something to act on while my subject keeps a step to
# take back: the cell I stand in shows me dimmed otherwise, and a press then is refused, as any property tool's is.
# A drawing in the middle of a stroke answers as its history stands, so I show lit while it keeps a step, and it
# refuses to take one back until the stroke ends (StretchableCanvasWdgt._undoNoSettle): a press then says so in a
# bubble beside the hand, "A stroke is under way" (the family's press: EditorContentPropertyChangerButtonWdgt.activated).
# What flips that answer -- a step recorded or taken, a caret built or torn down, a mark of a surface's history moved
# off it or back -- is announced (WorldWdgt.noteUndoAnswersChanged, and the world's once-per-cycle look,
# WorldWdgt._keepEditingOnScreenNoSettle), and my toolbar re-reads me. I mirror no state of my subject, so I am never
# the active tool.
#   My face is the undo arrow (UndoIconAppearance). The redo cell (RedoButtonWdgt) is me with another verb,
# can-reader and face.
# scripting API calls: PanelWdgt.undo, StringWdgt.undo

class UndoButtonWdgt extends EditorContentPropertyChangerButtonWdgt

  toolTipMessage: "undo"

  verb: "undo"

  # MY CAN-READER: the name of the undo protocol's query my subject answers true while my verb would act on it
  canReader: "canUndo"

  #: initialization

  createAppearance: -> new UndoIconAppearance @

  #: editing

  # MY SUBJECT NOW: what an undo acts on within the window I work for (WorldWdgt.undoSubject), while its
  # can-reader answers true; else undefined. In place of the style the family is handed: an undo acts on a
  # history, which a text keeps behind its live caret and a drawing in its canvas, and a style never keeps.
  _subjectOfferingMyVerb: ->
    subject = world.undoSubject ToolbarWdgt.hostWindowOf @
    subject if subject?[@canReader]?() is true
