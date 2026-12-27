// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroEveryPieceOfArtIsMadeByItsRow;

SystemTest_macroEveryPieceOfArtIsMadeByItsRow = {
    "timeRecorded": "2026-12-27T00:00:00.000Z",
    "description": "Macro test: every piece of art a toolbar offers comes out of its cell as its product row makes it — by a click and by a drag, at the row's size, whatever the picture in the cell shows — and a pointer resting on its cell is shown the row's name.",
    "intent": "A piece of art a toolbar offers (a rectangle, a map pin, a heart, an arrow) is a row of the product table (AuthoringProducts), as a text box is: the row states what makes it and the size it comes at, and the toolbars list it by name. Such a row has no glyph, so its cell shows the product itself (CreatorButtonWdgt.pictureForMyCell) and the row's creator lies over it as the cell's lid (ToolPanelWdgt._cellFor): a click on the cell places the row's product, a drag out of it carries one, and the lid's hover words are the row's name. This test takes every piece of art of the Slides and Dashboards toolbars both ways and reads what came out, by class and by size; holds that what a cell makes is its row's and never a copy of the picture in the cell; and shows that a pointer resting on a cell is told the piece's name.",
    "scenario": "Open a Slides toolbar in a floating window on a desktop with no other window, and make the window two cells wide (120 x 760) so that every cell shows. Click each of its twenty cells of art in turn, noting what the click placed on the desktop and removing it; then drag each cell out to a place of its own. Picture 1. Remove what was made. Make the picture in the rectangle's cell red (by a program); click that cell and drag it out to (700, 400). Move the pointer onto the heart's cell and let it rest there. Picture 2. Remove everything, open a Dashboards toolbar, its window as wide, and take each of its ten cells of art both ways.",
    "assertions": "The premise: the Slides toolbar holds twenty cells of art, all shown. One line names every one of them by its hover words with the class and size of the one widget both gestures made (a rectangle 200 x 130, a map pin 35 x 50, a speech bubble 130 x 100, the two logos and the sun 140 x 140, the vaporwave background 320 x 320, every other piece 80 x 80): a cell whose click and drag differ in class, size, number of widgets inside, or that hands out a template, reads as a difference in that line, and a cell with no hover words reads as 'undefined'. With the rectangle's picture red, its cell's click and its drag each give one rectangle in the colour the row makes one in. A pointer resting on the heart's cell is shown 'heart', raised by the cell's lid (under a finger, which rests nowhere, no tip). The Dashboards toolbar shows its ten cells of art, and a second line reads them the same way. image_1: the Slides toolbar and its twenty pieces of art laid out on the desktop, each at its own size. image_2: the toolbar with its rectangle's picture red and the heart's name by the heart's cell (a mouse); the two grey rectangles the red cell gave.",
    "provenance": "Authored new (never recorded) on 2026-12-27 for the plan docs/plans/stock-cells-as-product-rows (unit U1), which made the twenty pieces of art rows of the product table: until then a piece of art was an instance built by its toolbar at a size its class stated (toolExtent), handed out as a copy by the lid every Template wears, and sixteen of the twenty had no hover words. The walk and its one-line reading are those of SystemTest_macroEveryCreatorMakesItsProduct, which reads the cells whose TOOL is a creator; this one reads the cells whose LID is one. High-level, so exact positions are authored, not significant: a cell is found by its lid's hover words.",
    "tags": [
        "macro",
        "toolbar",
        "creator",
        "ProductCatalog",
        "CreatorButtonWdgt",
        "tooltip",
        "drag"
    ],
    "testDuration": 60000
};
