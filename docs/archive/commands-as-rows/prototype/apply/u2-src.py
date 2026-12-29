#!/usr/bin/env python3
"""u2-src.py <abs Fizzygum clone> : UNIT 2's source edits -- a text's own menu builds its rows of the text commands
(the font, bold, italic, the three alignments) from the command tables, through CommandCatalog.

Every anchor is asserted to occur exactly once BEFORE the first write; nothing is written unless all do.
"""
import sys, os

F = sys.argv[1]
edits = {}   # path -> [(old, new)]


def edit(path, old, new):
    edits.setdefault(path, []).append((old, new))


# ---------------------------------------------------------------- CommandCatalog: the menu half
CC = 'src/CommandCatalog.coffee'
edit(CC,
     """# its act, and the state it shows. A toolbar's cell reads its command's row through me (CommandButtonWdgt, which
# finds what to act on at each press).
""",
     """# its act, and the state it shows. A toolbar's cell reads its command's row through me (CommandButtonWdgt, which
# finds what to act on at each press), and a widget's own menu builds its rows of the same commands from them
# (addRowTo: a text's menu, over the text).
""")
edit(CC,
     """# A ROW IS NOT A MENU ROW'S RECORD (CommandSpec): a row here says what a command IS, whatever it is asked of, and
# holds no subject; a CommandSpec is one row of one menu, bound to its target.
""",
     """# A ROW IS NOT A MENU ROW'S RECORD (CommandSpec): a row here says what a command IS, whatever it is asked of, and
# holds no subject; a CommandSpec is one row of one menu, bound to its target. A menu's row for a command is a
# CommandSpec all the same, made from the command's row for one subject (addRowTo), so nothing is stated twice.
""")
edit(CC,
     """  # A CHOICE'S VALUES, each a [value, label] pair, in the order a menu shows them
  @choicesOf: (commandName) ->""",
     """  # A MENU'S ROW FOR A COMMAND OVER ONE SUBJECT, added to `menu`: what a widget's own menu shows of the commands a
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
  @choicesOf: (commandName) ->""")

# ---------------------------------------------------------------- StringWdgt: the rows, and the four members gone
SW = 'src/basic-widgets/StringWdgt.coffee'
edit(SW,
     """  # THE MENU ADAPTER. A menu/button action is dispatched as
  #   target[action].call target, theButton, subject, arg1, arg2   (ButtonWdgt)
  # so the picked font necessarily rides slot 3 and the menu item arrives in slot 1. That fixed
  # foreign convention is the only reason for the ignored slots — code setting a font wants the
  # plain setFontName above, because passing `undefined, undefined` to reach past a dispatcher's
  # slots is the hole R3 names (docs/architecture/constructor-and-parameter-conventions.md).
  setFontNameFromMenu: (ignored, ignored2, theNewFontName) ->
    @setFontName theNewFontName

""", "")
edit(SW,
     """  # ONE READER PER STATE my text menu's rows tick on (_addTextMenuEntries), each announced where it changes: the
  # three rows of an alignment axis share their axis's reader, each ticked at its own value. A weight, slant,
  # header line or mask never set answers false, not undefined, so a row's comparison to true holds. Of
  # them, a program reads my weight, my slant and my alignment back by the same readers. Here: am I drawn
  # bold (setBold)?
""",
     """  # ONE READER PER STATE: what a program reads my weight, my slant, my font and my alignment back by, and what
  # my text menu's own rows tick on (_addTextMenuEntries: my header line, my mask, my vertical alignment and my
  # fitting; the rows of a text COMMAND -- bold, italic, the font, a horizontal alignment -- are built from the
  # command's row and tick on what it reads, CommandCatalog.addRowTo). Each is announced where it changes: the
  # three rows of an alignment axis share their axis's reader, each ticked at its own value. A weight, slant,
  # header line or mask never set answers false, not undefined, so a row's comparison to true holds. Here: am I
  # drawn bold (setBold)?
""")
edit(SW,
     """  # THE FONTS A FONTS MENU OFFERS, in menu order, each stack paired with the label it shows — ONE list
  # for every fonts menu (mine, and the text toolbar's font cell's, whose command names me: CoreCommands), so the
  # menus are built by iterating it rather than by hand-numbered rows.
""",
     """  # THE FONTS A FONTS MENU OFFERS, in menu order, each stack paired with the label it shows — ONE list
  # for every fonts menu (the one my menu's font row opens and the one the text toolbar's font cell opens, both
  # built from the font command's row, which names me: CoreCommands), so the menus are built by iterating it
  # rather than by hand-numbered rows.
""")
edit(SW,
     """  # My text menu's "Font" submenu, opened by that row (slot 1), beside which it stands
  # (MenuWdgt.popUpAtHand).
  fontsMenu: (menuItem, targetWidget)->
    menu = new MenuWdgt menuItem, target: targetWidget, title: "Fonts"

    # Each row DECLARES that it shows my current font; it is born with the right tick and re-derives
    # it whenever I announce a change, here and in every other open copy of this menu. Nothing
    # indexes rows[1..9] any more — that hand-numbering broke the day anyone added a divider, and it
    # could only ever fix up the ONE menu whose item had just been clicked. A font is an edit, so
    # each row is enabled while I may be edited (_editingRowEnablement), its tick greyed with it.
    editable = @_editingRowEnablement()
    for [ fontStack, menuLabel ] in StringWdgt.fontStackMenuEntries()
      menu.addMenuItem menuLabel, @, "setFontNameFromMenu",
        arg1: fontStack
        reflection: MenuRowReflectionSpec.tickWhen @, "currentFontName", fontStack, menuLabel
        enablement: editable

    menu.popUpAtHand()


""", "")
edit(SW,
     """  # My text rows: content, font, style, then alignment and fitting
  # (_addAlignmentAndFittingMenuEntries). TextWdgt extends them with its own. Every one of them edits
  # me, so content in VIEW mode (sitsInViewModeContent) offers none of them: it refuses restyling
  # from my menu as it does from the editing tools (WorldWdgt.editableEditorFocus). A menu built in
  # edit mode and left open across a flip greys them instead (_editingRowEnablement).
""",
     """  # My text rows: content, font, style, then alignment and fitting
  # (_addAlignmentAndFittingMenuEntries). TextWdgt extends them with its own. Every one of them edits
  # me, so content in VIEW mode (sitsInViewModeContent) offers none of them: it refuses restyling
  # from my menu as it does from the editing tools (WorldWdgt.editableEditorFocus). A menu built in
  # edit mode and left open across a flip greys them instead (_editingRowEnablement).
  #   THE ROWS OF A TEXT COMMAND -- the font, bold, italic, and below the three alignments -- ARE THE COMMAND'S
  # ROW, asked of me (CommandCatalog.addRowTo): the act, the tick and the font's menu of values are the ones the
  # toolbar's cell of that command has, read from the one row that states the command (CoreCommands). Where my
  # menu words a command otherwise than its name, the row is handed my words.
""")
edit(SW,
     """    menu.addMenuItem "Font", @, "fontsMenu", closesUnpinnedPopUps: false, opensSubmenu: true, toolTip: "pick a font", enablement: editable

    # a STATE is drawn as a TICK, never typed into a label (owner ruling 2026-11-18): each row keeps ONE label
    # whatever my state, and SHOWS the state through its reflection (MenuRowReflectionSpec.tickWhen over one reader
    # per state), so a menu left open re-ticks as the state changes by any route
    menu.addMenuItem "Bold", @, "toggleWeight",
      reflection: MenuRowReflectionSpec.tickWhen @, "drawsBold", true, "Bold"
      enablement: editable
    menu.addMenuItem "Italic", @, "toggleItalic",
      reflection: MenuRowReflectionSpec.tickWhen @, "drawsItalic", true, "Italic"
      enablement: editable
""",
     """    CommandCatalog.addRowTo menu, "change font", @, label: "Font", toolTip: "pick a font", enablement: editable

    # a STATE is drawn as a TICK, never typed into a label (owner ruling 2026-11-18): each row keeps ONE label
    # whatever my state, and SHOWS the state through its reflection (a command's row through the command's own
    # state; a row of mine through MenuRowReflectionSpec.tickWhen over one reader per state), so a menu left open
    # re-ticks as the state changes by any route
    CommandCatalog.addRowTo menu, "bold", @, enablement: editable
    CommandCatalog.addRowTo menu, "italic", @, enablement: editable
""")
edit(SW,
     """    menu.addMenuItem "← Align left", @, "alignLeft",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentHorizontalAlignment", AlignmentSpecHorizontal.LEFT, "← Align left"
      enablement: editable
    menu.addMenuItem "∸ Align center", @, "alignCenter",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentHorizontalAlignment", AlignmentSpecHorizontal.CENTER, "∸ Align center"
      enablement: editable
    menu.addMenuItem "→ Align right", @, "alignRight",
      reflection: MenuRowReflectionSpec.tickWhen @, "currentHorizontalAlignment", AlignmentSpecHorizontal.RIGHT, "→ Align right"
      enablement: editable
""",
     """    CommandCatalog.addRowTo menu, "align left", @, label: "← Align left", enablement: editable
    CommandCatalog.addRowTo menu, "align center", @, label: "∸ Align center", enablement: editable
    CommandCatalog.addRowTo menu, "align right", @, label: "→ Align right", enablement: editable
""")
edit(SW,
     """  # (_addTextMenuEntries), and so offered only where I may be edited, and enabled only while I may
  # (_editingRowEnablement). Every alignment is offered, the current one ticked: the three rows of an axis read
  # that axis's ONE reader, each ticked at its own value.
""",
     """  # (_addTextMenuEntries), and so offered only where I may be edited, and enabled only while I may
  # (_editingRowEnablement). Every alignment is offered, the current one ticked: the three rows of the horizontal
  # axis are the three alignment commands' (each lit at its own value of my one alignment), the three of the
  # vertical axis read that axis's ONE reader, each ticked at its own value.
""")
edit(SW,
     """  # my text menu's "Bold" row: the weight I draw in flipped
  toggleWeight: ->
    @setBold not @isBold

""", "")
edit(SW,
     """  # my text menu's "Italic" row: my slant flipped
  toggleItalic: ->
    @setItalic not @isItalic

""", "")

# ---------------------------------------------------------------- the pointers at the note that moved
for path, old, new in [
    ('src/SaveShortcutPromptWdgt.coffee', "(the shape StringWdgt.setFontNameFromMenu describes:", "(the shape CommandCatalog.performFromMenu describes:"),
    ('src/basic-widgets/ViewportWdgt.coffee', "# THE MENU ADAPTER (see StringWdgt.setFontNameFromMenu for the shape): the", "# THE MENU ADAPTER (see CommandCatalog.performFromMenu for the shape): the"),
    ('src/basic-widgets/PanelWdgt.coffee', "# THE MENU ADAPTER (see StringWdgt.setFontNameFromMenu for the shape): the menu items", "# THE MENU ADAPTER (see CommandCatalog.performFromMenu for the shape): the menu items"),
    ('src/Wallpaper.coffee', "# THE MENU ADAPTER (see StringWdgt.setFontNameFromMenu for the shape): a menu action is", "# THE MENU ADAPTER (see CommandCatalog.performFromMenu for the shape): a menu action is"),
    ('src/basic-widgets/Widget.coffee', "# PanelWdgt.makeFolderFromMenu and StringWdgt.setFontNameFromMenu. ButtonWdgt dispatches a FIXED", "# PanelWdgt.makeFolderFromMenu and CommandCatalog.performFromMenu. ButtonWdgt dispatches a FIXED"),
    ('src/app-kit/OverflowChevronButtonWdgt.coffee', "# THE MENU ADAPTER (see StringWdgt.setFontNameFromMenu for the shape): dispatch fills the", "# THE MENU ADAPTER (see CommandCatalog.performFromMenu for the shape): dispatch fills the"),
    ('buildSystem/check-menu-actions.js', "// existing spelling (PanelWdgt.makeFolderFromMenu, StringWdgt.setFontNameFromMenu).", "// existing spelling (PanelWdgt.makeFolderFromMenu, CommandCatalog.performFromMenu)."),
    ('docs/architecture/constructor-and-parameter-conventions.md', "`StringWdgt.setFontNameFromMenu` already use)", "`CommandCatalog.performFromMenu` already use)"),
    ('src/SimpleTextWdgt.coffee', "# toggleWeight / toggleItalic / toggleIsPassword all re-flow the box AND nudge the", "# setBold / setItalic / toggleIsPassword all re-flow the box AND nudge the"),
    # the layering gate's comments name the settling text setters by hand; the list itself is derived
    # (lib/settling-setters.js), and has read setBold and setItalic since the toggles became their callers
    ('buildSystem/check-layering.js', " *      toggleWeight / toggleItalic / toggleIsPassword), or recalculateLayouts.", " *      setBold / setItalic / toggleIsPassword), or recalculateLayouts."),
    ('buildSystem/check-layering.js', "// setFontSize, setFontName, toggleWeight, toggleItalic, toggleIsPassword — lib/settling-setters.js). Each", "// setFontSize, setFontName, setBold, setItalic, toggleIsPassword — lib/settling-setters.js). Each"),
    ('buildSystem/lib/settling-setters.js', "//     toggleWeight, toggleItalic, toggleIsPassword, setText, setFontSize. sizeToTextAndDisableFitting", "//     setBold, setItalic, toggleIsPassword, setText, setFontSize. sizeToTextAndDisableFitting"),
    ('buildSystem/lib/settling-setters.js', "// subtree is a different method the name match cannot tell apart — SheetCellStyle's toggleWeight /\n// toggleItalic / setFontName / setFontSize restyle a sheet cell — and is not held: every name match in", "// subtree is a different method the name match cannot tell apart — SheetCellStyle's setBold /\n// setItalic / setFontName / setFontSize restyle a sheet cell — and is not held: every name match in"),
]:
    edit(path, old, new)

# ---------------------------------------------------------------- assert every anchor, then write
texts = {}
for path, pairs in edits.items():
    full = os.path.join(F, path)
    text = open(full, encoding='utf-8').read()
    probe = text
    for old, new in pairs:
        assert probe.count(old) == 1, '%s: anchor occurs %d times: %r' % (path, probe.count(old), old[:90])
        probe = probe.replace(old, new)
    texts[full] = probe
for full, text in texts.items():
    with open(full, 'w', encoding='utf-8') as f:
        f.write(text)
print('u2-src: %d files edited, %d edits' % (len(texts), sum(len(p) for p in edits.values())))
