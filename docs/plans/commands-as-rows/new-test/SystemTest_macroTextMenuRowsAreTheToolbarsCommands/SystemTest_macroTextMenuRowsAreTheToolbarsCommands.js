// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroTextMenuRowsAreTheToolbarsCommands;

SystemTest_macroTextMenuRowsAreTheToolbarsCommands = {
    "timeRecorded": "2026-12-28T00:00:00.000Z",
    "description": "Macro test: a paragraph's own menu and its window's text toolbar show the same commands, so a press on either moves the other's state, and a copy of the pinned menu acts on the same paragraph.",
    "intent": "Hold the menu half of the command tables. A text's menu builds its rows for bold, italic, the three horizontal alignments and the font from the rows a toolbar's cells read (CommandCatalog.addRowTo), and those rows dispatch to the catalog with the text as an argument. So each of those menu rows is pressed here and held to three things at once, written out press by press: what the paragraph becomes, which menu rows are ticked, and which toolbar cells are lit. Then the cells are pressed and the menu's ticks must follow, and a copy of the pinned menu must act on the same paragraph, since a copied row's target is a class and its subject an argument.",
    "scenario": "Open a 700-wide Docs Maker. Open its paragraph's own menu (a right-click, the hierarchy row standing for it), pin it by its header and drag it clear of the window. Press, in the pinned menu: Italic twice, Align center, Align right, Align left, Bold. Press its font row and, in the Fonts menu that opens, Georgia; press the font row again, read which font is ticked, and destroy that Fonts menu. Press the toolbar's bold cell, then its align center cell. Duplicate the pinned menu (Widget.duplicate), drag the copy clear, and press the copy's Italic. Destroy both menus and the Docs Maker.",
    "assertions": "Values only. The fixture: the paragraph is the editor focus, the pinned menu stands clear of the window, every cell of the text bar is in view, and as born the paragraph is plain Arial at the left with the menu's Align left row ticked and the align left cell lit. After each press in the menu: the paragraph's weight, slant, font and alignment, exactly which of the menu's five state rows are ticked, and exactly which of the bar's cells are lit (the row and the cell of one command always agree). The font's row opens a Fonts menu of nine; its Georgia sets the paragraph's font, and the menu opened again ticks Georgia alone. After a press on the bar's bold cell and then its align center cell: the same three readings, the menu's ticks following the cells. The copy stands clear of the window and of the original; its Italic row slants the paragraph, and the Italic row is ticked in both menus.",
    "provenance": "Authored 2026-12-28 for the commands-as-rows arc (unification survey §6), unit 2: a text's menu rows for its commands are built from the command tables, and the text's own toggleWeight, toggleItalic, fontsMenu and setFontNameFromMenu went. A reach instrument over the suite showed that no test pressed the menu's Align left row: a plant making that row do nothing passed every test that reaches it. This test is where that plant fails, and it holds a menu row and a toolbar cell of one command to each other in both directions.",
    "tags": [
        "macro",
        "menu",
        "toolbar",
        "commands",
        "CommandCatalog",
        "StringWdgt"
    ],
    "testDuration": 40000
};
