// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes;

SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes = {
    "timeRecorded": "2026-12-27T00:00:00.000Z",
    "description": "Macro test: in a toolbar's overflow menu the row of a piece of art carries the name a pointer resting on its cell is told — the name of its product row.",
    "intent": "A toolbar too long for its window keeps the tools that do not fit behind a chevron, whose menu lists them one row each (OverflowChevronButtonWdgt.actOnClick). A row names its tool by the hover words of its cell's lid where the lid has some, else by the tool's own word (its toolName, its tooltip, its colloquial name). The lid of a piece of art is its product's creator, whose hover words are the product's name (CreatorButtonWdgt), so a piece of art has ONE name: what a pointer resting on its cell is told is what its overflow row says. Without that rule the row falls back to the picture's own word, the name of its class for sixteen of the twenty pieces ('heart icon', 'arrow N icon'), beside a hover that says 'heart'.",
    "scenario": "Open a Slides toolbar in a floating window that hugs it, one cell wide, at (300, 10): eleven of its pieces of art do not fit the desktop's height and stand behind the chevron. Click the chevron. Take the picture. Click the menu's 'Arrow SE' row. Destroy the window and the arrow.",
    "assertions": "The premise: the eleven cells behind the chevron are pieces of art, and their lids' hover words are 'Fizzygum logo with text', 'vaporwave background', 'vaporwave sun' and the eight arrows' ('arrow N' to 'arrow SE'). The menu's rows read those same words, each capitalised as a row is. A click on the 'Arrow SE' row places one arrow, 80 x 80, and puts the menu away. image_1: the toolbar, its chevron, and the menu of eleven rows, each with a small picture of its piece and its name.",
    "provenance": "Authored new (never recorded) on 2026-12-27 for the plan docs/plans/stock-cells-as-product-rows (unit U2). Unit U1 gave every piece of art the name of its product row as its hover words; the overflow menu still named a row by the tool in the cell, the picture, whose own word is the name of its class. High-level, so exact positions are authored, not significant: a row is found by its words.",
    "tags": [
        "macro",
        "toolbar",
        "menu",
        "OverflowChevronButtonWdgt",
        "CreatorButtonWdgt"
    ],
    "testDuration": 20000
};
