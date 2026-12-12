# THE REDO CELL of a toolbar: a press brings back the step undone last of what an undo acts on
# (WorldWdgt.undoSubject). The undo cell (UndoButtonWdgt) resolving its subject the same way, with the undo
# protocol's "redo" as its verb and "canRedo" as its can-reader, and the redo arrow as its face
# (RedoIconAppearance): I am dimmed exactly while there is nothing to redo.
# scripting API calls: StretchableCanvasWdgt.redo, StringWdgt.redo

class RedoButtonWdgt extends UndoButtonWdgt

  toolTipMessage: "redo"

  verb: "redo"

  canReader: "canRedo"

  #: initialization

  createAppearance: -> new RedoIconAppearance @
