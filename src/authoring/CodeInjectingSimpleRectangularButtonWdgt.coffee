# A TOOLBOX'S TOOL: a drawing choice cell of the piece "tool" (HolderChoiceButtonWdgt), naming one
# paint tool by its KEY (drawingChoice). I set my key on my holder and am the ACTIVE tool exactly while
# my holder holds it, as every choice cell does; what is mine is what a press on a TOOL means beyond
# holding it, what a person edits of me, and my name.
#
# WHAT A PERSON EDITS OF ME is the person's tool my key names (_memberToEdit: DrawingTool.of, one per
# key per person), opened on its first member: my menu's "Edit code" row opens the inspector on it
# (Widget.inspectMemberToEdit). A Save there writes the person's ONE table of
# edited tools (DrawingToolBase.sourceChanged -> User.overrideDrawingTool), so every toolbox's cell for
# my key, docked or floating, opens the same tool, and every surface using my key takes the edit up at
# its next use.
#
# I LOOK LIKE EVERY OTHER TOOL: I paint nothing of my own -- my face is my picture, a face widget in
# the toolbarGlyph ink (my toolbox builds it so), and my hover / press state and whether I am the
# ACTIVE tool show on the tool cell I stand in.

class CodeInjectingSimpleRectangularButtonWdgt extends HolderChoiceButtonWdgt

  # the piece I choose: the TOOL in hand. My choice is a tool KEY ('pencil' | 'brush' | …): the key I
  # set on my holder, the key my "Edit code" row edits, and my name. A KEY rather than my identity, because the
  # fact outlives every toolbox that shows it (User).
  drawingPiece: "tool"

  #: initialization

  # `face` is the icon I show; `toolKey` names the command I am, and names me as a tool too (my
  # toolName: my tooltip, the row a toolbar's overflow shows for me), whatever my face would say -- a
  # face may be no tool's (the spray can is also Draw's own icon), and a key IS the tool's name.
  constructor: (face, toolKey) ->
    super toolKey, face: face, toolName: toolKey

  #: printing

  # WHAT A PERSON CALLS ME: the tool my key names, in the very words that tool answers
  # (DrawingToolBase.colloquialNameForKey: "pencil tool"), so my own menu's title, the row naming me in a
  # hierarchy menu or a chooser, and an inspector's window title say what my "Edit code" row opens.
  colloquialName: ->
    DrawingToolBase.colloquialNameForKey @drawingChoice

  #: event handling

  # THE SECOND TAP'S MEANING IS MINE: tapping the tool my holder already holds puts it DOWN, an empty
  # hand, which is a fact about the GESTURE -- the holder's verb only states what is held, so nothing
  # that merely re-states a tool, a restored snapshot included, can be mistaken for a second tap.
  _choiceAPressHolds: ->
    if @isActiveTool() then undefined else @drawingChoice

  #: member editing

  # WHAT A PERSON EDITS OF ME: the person's tool my key names (DrawingTool.of: one per key per person,
  # whichever toolbox's cell asks, docked or floating), opened on its FIRST member -- a stock tool's
  # leads with the hook a stroke opens with and the verbs the tool uses (DrawingTool.stockRecipes), and
  # an edited tool keeps its members' order. Asked by my menu's "Edit code" row
  # (Widget.inspectMemberToEdit). A key naming no tool answers nothing, and a tool with no member
  # opens on none.
  _memberToEdit: ->
    tool = DrawingTool.of @drawingChoice
    {subject: tool, member: Object.keys(tool.memberSources())[0]}  if tool?
