# THE REDO ARROW: the undo arrow's mirror -- the same U-turn with its head pointing RIGHT, the way on
# to the step that was undone. Every part, every size and every rule are the undo arrow's
# (UndoIconAppearance draws both), mirrored about the square's centre column, so the pair stand in
# their cells as one drawing and its reflection, pixel for pixel. The face of the redo tool: the whole
# 44 x 44 tool cell, and a 24 px picture on the toolbar's overflow menu.

class RedoIconAppearance extends UndoIconAppearance

  POINTS: "right"
