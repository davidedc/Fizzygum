# A TOOLBOX'S TOOL: a drawing choice cell of the piece "tool" (HolderChoiceButtonWdgt), naming one
# paint tool by its class's NAME (drawingChoice: "PencilMarkWdgt", "Spray2MarkWdgt"). I set that name on my
# holder and am the ACTIVE tool exactly while my holder holds it, as every choice cell does; what is mine
# is what a press on a TOOL means beyond holding it, what a person may make or edit of me, and my name.
#
# A STOCK TOOL IS NEVER EDITED FROM ME: "Make my own" (makeMyOwn) makes a tool of the person's own from
# mine -- a SUBCLASS of my tool class, made here in its package under the next free name ("Spray2MarkWdgt"
# from SprayMarkWdgt), which every toolbox shows in a cell of its own (ToolbarWdgt._codeChangedNoSettle) --,
# has the holder my press arms take it in hand, and opens the ordinary inspector on it. A tool MADE HERE
# (SourceVault.isMadeHere) is edited from me: my "Edit code" row opens the inspector on its class
# (_memberToEdit, Widget.inspectMemberToEdit), and every drawing's next stroke runs the edit, the class
# being what a stroke's mark is made from.
#
# MY ROWS, the same in both modes (_addPaintToolMenuEntries): "Make my own" where the code tools can
# come (makeMyOwn); "Paint verbs", where the verbs a tool's code speaks are found (openPaintVerbs); and,
# on a tool made here, "Remove this tool" (removeThisTool).
#
# I LOOK LIKE EVERY OTHER TOOL: I paint nothing of my own -- my face is my picture, a face widget in
# the toolbarGlyph ink (my toolbox builds it so; a tool made from another wears its face), and my hover /
# press state and whether I am the ACTIVE tool show on the tool cell I stand in. A tool whose name carries
# a number shows it too, at my lower-right corner (ToolVariantNumberWdgt), a child of mine built with me.

class PaintToolButtonWdgt extends HolderChoiceButtonWdgt

  # the piece I choose: the TOOL in hand. My choice is a tool class's NAME ("PencilMarkWdgt" | … | a tool
  # made here, "Spray2MarkWdgt"): the name I set on my holder, what my rows act on, and my name's source. A NAME
  # rather than my identity, because the fact outlives every toolbox that shows it (User).
  drawingPiece: "tool"

  #: initialization

  # `face` is the icon I show; `toolKey` is the name of the tool class I choose, and names me as a tool
  # too, in a person's words (my toolName: my tooltip, the row a toolbar's overflow shows for me,
  # MarkWdgt.wordsFor), whatever my face would say -- a face may be no tool's (the spray can is also
  # Draw's own icon; a tool made from another wears its face).
  constructor: (face, toolKey) ->
    super toolKey, face: face, toolName: MarkWdgt.wordsFor toolKey

  # MY CHILDREN: my face (ButtonWdgt's), then, while my tool's name carries a number (MarkWdgt.numberIn:
  # "Spray2MarkWdgt", a tool made from the spray), that number, at my lower-right corner
  # (ToolVariantNumberWdgt, placed by its corner knob). Built with me, once: a class's name never changes.
  _buildAndConnectChildrenNoSettle: ->
    super
    number = MarkWdgt.numberIn @drawingChoice
    return unless number?
    numberWdgt = new ToolVariantNumberWdgt number
    @_addNoSettle numberWdgt, layoutSpec: numberWdgt.cornerSpec
    return

  #: printing

  # WHAT A PERSON CALLS ME: my tool, in a person's words (MarkWdgt.wordsFor: "pencil tool"), so my own
  # menu's title, the row naming me in a hierarchy menu or a chooser say what I choose.
  colloquialName: ->
    MarkWdgt.wordsFor(@drawingChoice) + " tool"

  #: event handling

  # THE SECOND TAP'S MEANING IS MINE: tapping the tool my holder already holds puts it DOWN, an empty
  # hand, which is a fact about the GESTURE -- the holder's verb only states what is held, so nothing
  # that merely re-states a tool, a restored snapshot included, can be mistaken for a second tap.
  _choiceAPressHolds: ->
    if @isActiveTool() then undefined else @drawingChoice

  #: member editing

  # WHAT A PERSON EDITS OF ME: only a tool MADE HERE (SourceVault.isMadeHere) -- a stock tool is never
  # edited from me, "Make my own" makes one that is (makeMyOwn) -- its class edited through its
  # prototype (MemberRef.of: a class's prototype is edited as its class), opened on its lead member
  # (_leadMemberOf). Asked by my menu's "Edit code" row (Widget.inspectMemberToEdit). A name of no tool,
  # and a stock tool's, answer nothing, so neither offers the row.
  _memberToEdit: ->
    toolClass = MarkWdgt.named @drawingChoice
    return undefined unless toolClass? and SourceVault.isMadeHere toolClass.name
    {subject: toolClass.prototype, member: @_leadMemberOf toolClass}

  # THE MEMBER AN INSPECTOR ON `toolClass` OPENS ON: its first own member (the class's member record, in
  # its order), else the first own member of the nearest tool class it descends from that has any -- for
  # a tool just made from a stock one, that stock tool's first, a hook of its stroke -- below MarkWdgt,
  # whose members are the vocabulary rather than a tool's (the walk's `klass isnt MarkWdgt` is the line a
  # tool's list ends at, MarkWdgt.inheritedMembersEndAt, stated for the lead member, which stands strictly
  # below it); none where no class in between has a member.
  # An inherited one is chosen as an own one is (the inspector turns its list's Inherited on:
  # MemberListWdgt.chooseMember).
  _leadMemberOf: (toolClass) ->
    klass = toolClass
    while klass? and klass isnt MarkWdgt
      own = Object.keys klass.class?.nonStaticPropertiesSources ? {}
      return own[0]  if own.length > 0
      klass = klass.__super__?.constructor
    undefined

  #: menus

  # MY ROWS IN A DEVELOPER'S MENU: my base menu's (Widget.buildWidgetContextMenu, its "Edit code" among
  # them on a tool made here), then mine (_addPaintToolMenuEntries).
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @_addPaintToolMenuEntries menu

  # MY ROWS IN USER MODE, after my "Edit code" row where I offer one, in the menu of my own I get there
  # (Widget.buildContextMenu): mine (_addPaintToolMenuEntries).
  _addUserModeMenuEntries: (menu) ->
    @_addPaintToolMenuEntries menu

  # MY USER-MODE MENU'S TITLE, asked where I name no code to edit (a stock tool's cell, a name of no tool:
  # Widget.buildContextMenu): my name, as the menu holding "Edit code" is titled, since I offer my rows
  # (_addPaintToolMenuEntries) all the same.
  _userModeMenuTitle: ->
    @colloquialName()

  # MY PAINT TOOL ROWS, the one statement of them in the two menus that offer them (my developer's rows,
  # addWidgetSpecificMenuEntries; my user-mode rows, _addUserModeMenuEntries): "Make my own" where this
  # artifact ships the code tools (makeMyOwn); "Paint verbs" on every tool (openPaintVerbs); and, on a
  # tool made here (SourceVault.isMadeHere), "Remove this tool" (removeThisTool). No row opens a submenu.
  _addPaintToolMenuEntries: (menu) ->
    if world.parts.isAvailable "meta-tools"
      menu.addMenuItem "Make my own", @, "makeMyOwn", toolTip: "a tool of your own,\nmade from this one"
    menu.addMenuItem "Paint verbs", @, "openPaintVerbs", toolTip: "the verbs a tool's\ncode can use"
    return unless SourceVault.isMadeHere @drawingChoice
    menu.addMenuItem "Remove this tool", @, "removeThisTool", toolTip: "remove this tool\nfrom every toolbox"
    return

  # "Paint verbs": the code browser opened on the paint tools' class at its paint verbs, the category
  # holding every verb a tool's code speaks (MenusHelper.openCodeBrowserAt), so the verbs are found from
  # where a tool is edited. The four slots of a row's dispatch carry nothing I need.
  openPaintVerbs: ->
    menusHelper.openCodeBrowserAt "MarkWdgt", "paint verbs"
    return

  # "Make my own", the one gesture of "duplicate first": a SUBCLASS of my tool class, made here in its
  # package (PackageRef.addClassNamed: recorded for the world's save, every widget told, so every toolbox
  # gains its cell) under the next free name (MarkWdgt.aNameAToolMadeFromCanTake: "Spray2MarkWdgt" from
  # SprayMarkWdgt), taken in hand by the holder my press arms (_holder: the window my toolbox works for, else
  # the person), and the ordinary inspector opened on it, on its lead member (_leadMemberOf). Through the
  # door every reach into the lazy `meta-tools` part takes (Widget.spawnInspector's comment has the law:
  # every already-loaded case runs inline, so the class, the cell and the inspector stand in the cycle of
  # the press). ANSWERS A PROMISE of the browser it opened, undefined in it where nothing opened: an
  # artifact without the code tools, a cell destroyed while the part came, a name of no tool, a refusal
  # (said beside the hand: Refusal.saidBy). The four slots of a row's dispatch carry nothing I need.
  makeMyOwn: ->
    return Promise.resolve undefined unless world.parts.isAvailable "meta-tools"
    Promise.resolve world.parts.whenAllLoaded ["meta-tools"], =>
      # door-callback law (PartsRegistry's header): I can die while the part is in flight
      return if @destroyed
      original = MarkWdgt.named @drawingChoice
      return unless original?
      made = Refusal.saidBy @, => (new PackageRef SourceVault.partOf original.name).addClassNamed (MarkWdgt.aNameAToolMadeFromCanTake original), extending: original
      return unless made?
      @_holder().holdDrawingChoice "tool", made.name
      @spawnInspector made.prototype, member: @_leadMemberOf made

  # "Remove this tool": my tool class, made here, removed as any class made here is (PackageRef.removeClass:
  # refused, by a thrown Refusal said beside the hand, where it cannot go -- a tool made from it among the
  # reasons; else every inspector on it destroyed, the class forgotten, every widget told, so every
  # toolbox lets its cell go, mine among them), then every holder that held it holds the tool it was made
  # from (User.everyHolderOfTheToolHolds). Everything read of me is read before the removal, whose
  # notification destroys me. The four slots of a row's dispatch carry nothing I need.
  removeThisTool: ->
    return unless world.parts.isAvailable "meta-tools"
    world.parts.whenAllLoaded ["meta-tools"], =>
      return if @destroyed
      toolClass = MarkWdgt.named @drawingChoice
      return unless toolClass? and SourceVault.isMadeHere toolClass.name
      name = toolClass.name
      original = toolClass.__super__.constructor.name
      # removeClass answers nothing: `true` says it ran (saidBy answers undefined for a step refused)
      return unless Refusal.saidBy @, => (PackageRef.removeClass toolClass; true)
      User.everyHolderOfTheToolHolds name, original
      return
    return
