# CommandCatalog -- THE ONE READER OF THE COMMAND TABLES. A COMMAND is one thing a person asks of what they are
# working on: make it bold, align it left, take the last step back. What each one is stands in ONE row of a table:
# its act, and the state it shows. A toolbar's cell reads its command's row through me (CommandButtonWdgt, which
# finds what to act on at each press), and a widget's own menu builds its rows of the same commands from them
# (addRowTo: a text's menu, over the text).
#
# A ROW IS NOT A MENU ROW'S RECORD (CommandSpec): a row here says what a command IS, whatever it is asked of, and
# holds no subject; a CommandSpec is one row of one menu, bound to its target. A menu's row for a command is a
# CommandSpec all the same, made from the command's row for one subject (addRowTo), so nothing is stated twice.
#
# ⚠ A TABLE LIVES IN THE PART OF WHAT ITS ROWS NAME, as a product table does (ProductCatalog). CoreCommands is
# core's: what a text's style is asked, and the undo pair. AuthoringCommands is the authoring part's: what only
# its toolbars offer (a sheet cell's tools, the snippets window, whose app class its row names bare). I am the one
# place that knows which tables there are; each part's is asked for behind its own existence test, so a command
# of a part that is absent, or not fetched yet, is simply not on offer. A command's NAME is its key across the
# tables: rowOf answers the first table that has it, so no two tables offer one name.
#   A command's FACE is not in its row: a face is an icon class of the authoring part, which core cannot name, and
# only a toolbar draws it (CommandButtonWdgt.faces).
#
# A ROW is a plain object, and its key in its table is the command's NAME, which is what a person reads of it: a
# cell's hover words. It states ONE ACT, of:
#     does (+ with)  the subject's method the command calls, with these arguments
#     flag           {field, set, onValue, offValue}: the field flipped between two values through its setter --
#                    set to the on value unless it holds it already, then to the off value. `onValue` and
#                    `offValue` name the members of the subject that hold the two; neither stated, they are true
#                    and false
#     steps          {from, by, to}: the field read, the next value computed from it, the setter handed it
#     choice         {title, of, field, set}: one value picked from a list, each a [value, label] pair that `of`
#                    answers; the subject's field holds the current one
#     launches       an app's class: a command with no subject
#   lit          {field, is}: for a `does` that sets one of several values (an alignment), the state it shows --
#                on while the subject's field is this value. A flag shows its own.
#   subject      WHOSE the subject is, where it is not the style the editor focus hands over: the name of the
#                world's query answering it ("undoSubject"), asked by a cell with the window its toolbar works
#                for (WorldWdgt.editorStyleSubject is what a row naming none is asked of)
#   onlyWhile    a query of the subject that must answer true for the command to act ("canUndo")
#   orInAStack   for an alignment: where its subject offers no such method, the alignment a widget standing in
#                a document's column takes in its stack (Widget.alignInStack)
#
# WHAT A SUBJECT MUST OFFER for a command to act on it is read off the act (needOf): the method it calls, the
# setter of the flag or the choice, the field a step is taken from. A subject that does not offer it is no
# subject, so a cell dims and refuses (CommandButtonWdgt) and a sheet's cell and a text are told apart by what
# each offers, never by class.
#
# ⚠ A row is written on ONE LINE, and `rows` is a method (AppCatalog.entries says why: the meta-system compiles
# each member's body alone, and a continuation line or a field starting on the next line does not survive that).
# A recipe that is more than one expression is a method of its table, named by the row through the class.

class CommandCatalog

  # THE TABLES THAT ARE IN THE PAGE, in the order a command is looked for
  @tables: ->
    tables = [CoreCommands]
    tables.push AuthoringCommands if AuthoringCommands?
    tables

  # A COMMAND'S ROW, by its name; undefined when no table in the page has one (an own row only: a name is data,
  # and `constructor` is no command)
  @rowOf: (commandName) ->
    for table in @tables()
      rows = table.rows()
      return rows[commandName] if Object::hasOwnProperty.call rows, commandName
    undefined

  # WHAT A SUBJECT MUST OFFER for a row's act: the method it calls, the setter of its flag or its choice, or the
  # field its step is taken from (a cell showing no number has no decimals to step from). A launch needs none.
  @needOf: (row) ->
    row.does ? row.flag?.set ? row.steps?.from ? row.choice?.set

  # CAN THIS COMMAND BE ASKED OF `subject` NOW? It offers what the act needs, and answers true to the row's
  # `onlyWhile` where it has one. A command with no subject can always be asked.
  @canBeAskedOf: (commandName, subject) ->
    row = @rowOf commandName
    return true if row.launches?
    return false unless subject?[@needOf row]?
    not row.onlyWhile? or subject[row.onlyWhile]?() is true

  # THE COMMAND, DONE on `subject`, which can be asked it (canBeAskedOf: whoever calls has asked). An act that
  # sets a property calls the subject's own public setter (setBold, setFontSize, ...), whose settle is the point:
  # a text's settles the text, a SheetCellStyle's re-styles its cell through its sheet's settle. So this is
  # called at event time and outside any pass: by a press on a cell (CommandButtonWdgt.activated). A choice is
  # not done here: a cell shows its values in a menu of its own, and a row of it calls choose.
  @perform: (commandName, subject) ->
    row = @rowOf commandName
    if row.launches?
      (new row.launches).launch()
    else if row.flag?
      subject[row.flag.set] (if @isOnFor commandName, subject then @_offValueOf row.flag, subject else @_onValueOf row.flag, subject)
    else if row.steps?
      subject[row.steps.to] row.steps.by subject[row.steps.from]
    else if row.orInAStack? and not subject[row.does]?
      subject.element.alignInStack row.orInAStack
    else
      subject[row.does] (row.with ? [])...
    return

  # DOES THIS COMMAND SHOW A STATE of its subject -- a flag, or one value it sets among several? One that does can
  # be ON (isOnFor); one that does not (a step, a choice, a launch, an undo) never is.
  @showsAState: (commandName) ->
    row = @rowOf commandName
    row.flag? or row.lit?

  # IS THE STATE THIS COMMAND SHOWS ON for `subject`: its flag at its on value, or its `lit` field at its
  # value. False for a command that shows none, for no subject, and for a subject the command cannot be asked of
  # (a widget in a document's column is aligned by an alignment's cell, and lights none).
  @isOnFor: (commandName, subject) ->
    row = @rowOf commandName
    return false unless subject? and @canBeAskedOf commandName, subject
    if row.flag?
      onValue = @_onValueOf row.flag, subject
      onValue? and subject[row.flag.field] is onValue
    else if row.lit?
      subject[row.lit.field] is row.lit.is
    else
      false

  @_onValueOf: (flag, subject) ->
    if flag.onValue? then subject[flag.onValue] else true

  @_offValueOf: (flag, subject) ->
    if flag.offValue? then subject[flag.offValue] else false

  # A MENU'S ROW FOR A COMMAND OVER ONE SUBJECT, added to `menu`: what a widget's own menu shows of the commands a
  # toolbar's cells show (a text's menu, over the text). The row says the command's name as a row words it
  # (CommandPanelWdgt.rowLabelOfValue; opts.label where the menu words it otherwise, opts.toolTip its hover words),
  # is ticked while the command's state is on for the subject, and acts as a press on the command's cell acts
  # (performFromMenu; a choice opens its values beside the row, openChoiceFromMenu). opts.enablement is the menu's
  # own answer to when its rows act (a text's: StringWdgt._editingRowEnablement).
  #   The tick reads me, asked with the command and the subject, and the SUBJECT announces it: the state is the
  # subject's, and every setter of it announces where it changes.
  @addRowTo: (menu, commandName, subject, opts = {}) ->
    label = opts.label ? CommandPanelWdgt.rowLabelOfValue commandName
    if @rowOf(commandName).choice?
      menu.addMenuItem label, CommandCatalog, "openChoiceFromMenu", arg1: commandName, arg2: subject, closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: opts.toolTip, enablement: opts.enablement
    else
      reflection = if @showsAState commandName then MenuRowReflectionSpec.tickWhen CommandCatalog, "isOnFor", true, label, readerArguments: [commandName, subject], announcedBy: subject
      menu.addMenuItem label, CommandCatalog, "performFromMenu", arg1: commandName, arg2: subject, toolTip: opts.toolTip, reflection: reflection, enablement: opts.enablement

  # THE MENU ADAPTER. A menu/button action is dispatched as
  #   target[action].call target, theButton, subject, arg1, arg2   (ButtonWdgt)
  # so what a row carries necessarily rides slots 3 and 4, and the menu item arrives in slot 1. That fixed
  # foreign convention is the only reason for the ignored slots -- code asking a command of a subject wants the
  # plain perform above, because passing `undefined, undefined` to reach past a dispatcher's slots is the hole
  # R3 names (docs/architecture/constructor-and-parameter-conventions.md). Here the command rides slot 3 and
  # its subject slot 4.
  @performFromMenu: (ignored, ignored2, commandName, subject) ->
    @perform commandName, subject

  # A CHOICE'S VALUES, opened beside the row that offers them (slot 1, the row: MenuWdgt.popUpAtHand): a row per
  # value, ticked while it is the subject's (announced by the subject, where its setter changes it), and enabled as
  # the row that opened them is (that row's own enablement record, which rows may share: it is immutable). The
  # menu's target is the SUBJECT, which is how each row is handed it (chooseFromMenu).
  @openChoiceFromMenu: (menuItem, ignored, commandName, subject) ->
    menu = new MenuWdgt menuItem, target: subject, title: @rowOf(commandName).choice.title
    for [ value, valueLabel ] in @choicesOf commandName
      menu.addMenuItem valueLabel, CommandCatalog, "chooseFromMenu", arg1: value, arg2: commandName, reflection: (MenuRowReflectionSpec.tickWhen CommandCatalog, "chosenFor", value, valueLabel, readerArguments: [commandName, subject], announcedBy: subject), enablement: menuItem.rowEnablement
    menu.popUpAtHand()

  # the menu adapter of a choice's value row (performFromMenu has the shape): the menu's subject, which is the
  # choice's, arrives in slot 2, the value rides slot 3 and the command slot 4
  @chooseFromMenu: (ignored, subject, value, commandName) ->
    @choose commandName, subject, value

  # A CHOICE'S VALUES, each a [value, label] pair, in the order a menu shows them
  @choicesOf: (commandName) ->
    @rowOf(commandName).choice.of()

  # THE VALUE A CHOICE HOLDS NOW for `subject`; undefined for none
  @chosenFor: (commandName, subject) ->
    subject?[@rowOf(commandName).choice.field]

  # A CHOICE MADE: `value` set on `subject` by the choice's setter. A subject that does not offer the setter is
  # left alone: the defence for a row pressed by other means than a person's press, which its enablement refuses.
  @choose: (commandName, subject, value) ->
    subject?[@rowOf(commandName).choice.set]? value
    return
