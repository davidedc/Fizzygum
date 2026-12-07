# A TOOLBOX'S TOOL: a drawing choice cell of the piece "tool" (HolderChoiceButtonWdgt), naming one
# paint tool by its KEY (drawingChoice). I set my key on my holder and am the ACTIVE tool exactly while
# my holder holds it, as every choice cell does; what is mine is what a press on a TOOL means beyond
# holding it, what a person edits of me, and my name.
#
# WHAT A PERSON EDITS OF ME is the person's tool my key names (_memberToEdit: DrawingTool.of, one per
# key per person), opened on its first member: my menu's "Edit code" row opens the inspector on it
# (Widget.inspectMemberToEdit), and the door tells the tool the holder my press arms as it opens
# (Widget.spawnInspector's holder). An edit there writes the person's tools
# (DrawingToolBase.sourceChanged): an edit of a STOCK tool makes a variant of it, the person's own
# ("spray 2"), which every toolbox of theirs shows in a cell of its own and the holder I stand for takes
# in hand; an edit of a variant rewrites it. So every toolbox's cell for my key, docked or floating,
# opens the same tool, and every surface using my key takes the edit up at its next use.
#
# MY ROWS, the same in both modes (_addPaintToolMenuEntries): "Paint verbs", where the verbs a tool's
# code speaks are found (openPaintVerbs); and, on a variant's cell, "Duplicate tool" (duplicateThisTool)
# and "Remove this tool" (removeThisTool).
#
# I LOOK LIKE EVERY OTHER TOOL: I paint nothing of my own -- my face is my picture, a face widget in
# the toolbarGlyph ink (my toolbox builds it so; a variant's cell wears its original's), and my hover /
# press state and whether I am the ACTIVE tool show on the tool cell I stand in. A variant's cell shows
# its number too, at my lower-right corner (ToolVariantNumberWdgt), a child of mine built with me.

class CodeInjectingSimpleRectangularButtonWdgt extends HolderChoiceButtonWdgt

  # the piece I choose: the TOOL in hand. My choice is a tool KEY ('pencil' | 'toothpaste' | … | a variant's
  # "spray 2"): the key I set on my holder, the key my "Edit code" row edits, and my name. A KEY rather
  # than my identity, because the fact outlives every toolbox that shows it (User).
  drawingPiece: "tool"

  #: initialization

  # `face` is the icon I show; `toolKey` names the command I am, and names me as a tool too (my
  # toolName: my tooltip, the row a toolbar's overflow shows for me), whatever my face would say -- a
  # face may be no tool's (the spray can is also Draw's own icon; a variant wears its original's), and
  # a key IS the tool's name.
  constructor: (face, toolKey) ->
    super toolKey, face: face, toolName: toolKey

  # MY CHILDREN: my face (ButtonWdgt's), then, while my key is a variant of the person's
  # (User.drawingToolVariantFor), its number, at my lower-right corner (ToolVariantNumberWdgt, placed by
  # its corner knob). Built with me, once: a variant's number never changes, and a stock key never
  # becomes a variant's.
  _buildAndConnectChildrenNoSettle: ->
    super
    number = world.user.drawingToolVariantFor(@drawingChoice)?.number
    return unless number?
    numberWdgt = new ToolVariantNumberWdgt number
    @_addNoSettle numberWdgt, layoutSpec: numberWdgt.cornerSpec
    return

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
  # a variant keeps its members' order. Asked by my menu's "Edit code" row
  # (Widget.inspectMemberToEdit). A key naming no tool answers nothing, and a tool with no member
  # opens on none. For the holder a press on me arms (HolderChoiceButtonWdgt._holder: the window my
  # toolbox works for, else the person), which the door tells the tool as its inspector opens
  # (Widget.spawnInspector), so that an edit of it making a variant arms the variant there
  # (DrawingToolBase.noteEditDoorOpenedFor).
  _memberToEdit: ->
    tool = DrawingTool.of @drawingChoice
    {subject: tool, member: Object.keys(tool.memberSources())[0], holder: @_holder()}  if tool?

  #: menus

  # MY ROWS IN A DEVELOPER'S MENU: my base menu's (Widget.buildWidgetContextMenu, its "Edit code" among
  # them), then mine (_addPaintToolMenuEntries).
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @_addPaintToolMenuEntries menu

  # MY ROWS IN USER MODE, after my "Edit code" row in the menu of my own I get there
  # (Widget.buildContextMenu): mine (_addPaintToolMenuEntries).
  _addUserModeMenuEntries: (menu) ->
    @_addPaintToolMenuEntries menu

  # MY USER-MODE MENU'S TITLE, asked where my key names no tool, so "Edit code" has nothing to open
  # (Widget.buildContextMenu): my name, as the menu holding "Edit code" is titled, since I offer my
  # rows (_addPaintToolMenuEntries) all the same.
  _userModeMenuTitle: ->
    @colloquialName()

  # MY PAINT TOOL ROWS, the one statement of them in the two menus that offer them (my developer's rows,
  # addWidgetSpecificMenuEntries; my user-mode rows, _addUserModeMenuEntries): "Paint verbs" on every tool
  # (openPaintVerbs); and, while my key is a variant of the person's (User.drawingToolVariantFor),
  # "Duplicate tool" (duplicateThisTool) and "Remove this tool" (removeThisTool). No row opens a submenu.
  _addPaintToolMenuEntries: (menu) ->
    menu.addMenuItem "Paint verbs", @, "openPaintVerbs", toolTip: "the verbs a tool's\ncode can use"
    return unless world.user.drawingToolVariantFor(@drawingChoice)?
    menu.addMenuItem "Duplicate tool", @, "duplicateThisTool", toolTip: "a new tool with\nthis one's code"
    menu.addMenuItem "Remove this tool", @, "removeThisTool", toolTip: "remove this tool\nfrom every toolbox"
    return

  # "Paint verbs": the code browser opened on the paint surface's class at its paint verbs, the category
  # holding every verb a tool's code speaks (MenusHelper.openCodeBrowserAt), so the verbs are found from
  # where a tool is edited. The four slots of a row's dispatch carry nothing I need.
  openPaintVerbs: ->
    menusHelper.openCodeBrowserAt "CanvasGlassTopWdgt", "paint verbs"
    return

  # "Duplicate tool": a new variant of the person's, of my variant's family and with a copy of its
  # members, the family's next number (User.addDrawingToolVariant: "spray 3" from "spray 2"), which every
  # toolbox of theirs shows; it is armed nowhere. Nothing, once my key is no variant of theirs. The four
  # slots of a row's dispatch carry nothing I need.
  duplicateThisTool: ->
    variant = world.user.drawingToolVariantFor @drawingChoice
    return unless variant?
    world.user.addDrawingToolVariant variant.basedOn, Object.fromEntries Object.entries variant.members
    return

  # "Remove this tool": my variant removed from the person's tools, every holder holding it falling back
  # to its original (User.removeDrawingToolVariant), and every toolbox letting its cell go, mine among
  # them. The four slots of a row's dispatch carry nothing I need.
  removeThisTool: ->
    world.user.removeDrawingToolVariant @drawingChoice
    return
