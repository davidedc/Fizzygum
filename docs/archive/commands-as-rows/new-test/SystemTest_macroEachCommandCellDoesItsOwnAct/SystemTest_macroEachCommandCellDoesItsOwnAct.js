// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroEachCommandCellDoesItsOwnAct;

SystemTest_macroEachCommandCellDoesItsOwnAct = {
    "timeRecorded": "2026-12-28T00:00:00.000Z",
    "description": "Macro test: each text command's toolbar cell does its own act and shows its own state, on a paragraph, on a sheet's selected cell and (an alignment) on a widget standing in a document's column.",
    "intent": "Hold every row of the command tables to what its command is. One cell class shows every command (CommandButtonWdgt), so what a press does and what a cell lights for is DATA: the command's row (CoreCommands, AuthoringCommands), read by CommandCatalog. A row stating another command's setter, field or value would pass every test that presses only Bold, so each text command's cell is pressed here on each kind of subject it has, and the expected style after each press is written out in the test, never read off the tables.",
    "scenario": "Ask for a cell of a command no table has. Open a 700-wide Docs Maker. Read which text cells have something to act on with nothing edited, then click into its paragraph. Press, in turn: italic twice, format as code twice, increase font size, decrease font size twice, increase font size, align center, align right, align left, bold twice. Embed a rectangle in the document's column, click it, and press align center, align right, align left. Destroy the Docs Maker. Launch the Sheets app, widen its window to 900 so that its bar shows every cell, type 1.5 into A1, select A1, and press: italic twice, increase font size, decrease font size twice, align center, align right, align left, more decimals, fewer decimals twice. Destroy the sheet's window.",
    "assertions": "Values only. The tables' roster, written out: the sixteen commands the two tables state, and the same sixteen in the table of faces, so a row added later fails here until it is listed. A cell asked for a command no table has is refused, the Error naming it. The fixture: every cell of the Docs Maker's text bar, and later of the sheet's bar, is in view. With nothing edited no text command has something to act on and no cell is lit; with the caret in the paragraph all nine have. After each press on the paragraph: its weight, slant, font, font size and alignment, and exactly which of the six state-showing cells are lit (italic lights italic; format as code sets the Mono stack and lights, and a second press sets Arial; a size steps two up and two down the ladder; an alignment lights its own cell alone). The rectangle in the column: only the three alignments can be asked of it, each press stands it at that place in its stack, and no cell lights. The sheet's A1: its format's bold, italic, font, font size, alignment and decimals after each press, and the cells lit (a cell with no alignment of its own lights none; more decimals shows two places, fewer one, then none).",
    "provenance": "Authored 2026-12-28 for the commands-as-rows arc (unification survey §6), unit 1: seventeen property-tool classes became sixteen rows read by one cell class. A reach instrument over the suite showed that no test pressed the italic, format-as-code, font-size or fewer-decimals cells, read an italic or format-as-code cell as lit, or aligned a widget in a document's column by a cell: a plant breaking any of those rows passed the whole suite. This test is where each of those plants fails.",
    "tags": [
        "macro",
        "toolbar",
        "commands",
        "spreadsheet",
        "CommandButtonWdgt",
        "CommandCatalog"
    ],
    "testDuration": 40000
};
