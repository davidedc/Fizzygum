// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroEveryCreatorMakesItsProduct;

SystemTest_macroEveryCreatorMakesItsProduct = {
    "timeRecorded": "2026-12-26T00:00:00.000Z",
    "description": "Every creator of the five toolbars that list creators makes its product, and the same thing by a click as by a drag: the sixteen products and the nine tool windows.",
    "intent": "A creator is a cell that makes something: a click on it places its product, a drag out of it carries one. Twenty-five creators stand in the toolbars, and before this test the recipes of twenty-one of them were run by no test, so a creator could make the wrong thing, or a thing of the wrong size, or one thing by a click and another by a drag, with the suite green. This test takes every creator both ways and reads what came out, by class and by size, and shows each product in a picture. It names no creator class: a creator is found as a cell whose tool is a creator button and is told from its neighbours by its hover words, so the test reads the same whether a creator is a class of its own or a row of a table.",
    "scenario": "Open a Dashboards toolbar in a floating window on a desktop with no other window. Click each of its eight creator cells in turn, noting what the click placed on the desktop and removing it; then drag each cell out to a place of its own. Picture 1. Remove what was made and do the same with the Slides toolbar's five creators. Picture 2. Do the same with the Patch programming toolbar's five and, on the same desktop, the Windows toolbar's three. Picture 3. Open a Super toolbar and, beside it, an empty document; click each of the toolbar's nine creators and stand the window each opens in a row; then drag the first creator out. Picture 4.",
    "assertions": "For each of the four product toolbars, one line names every creator by its hover words with the class and size of the one widget both gestures made: a creator whose click and drag differ in class, size, number of widgets inside, or that leaves a template behind, reads as a difference in that line. For the Super toolbar, one line names each creator by its whole hover words with the windows its click added to the desktop, while a document stands open there: a product's creator would place into that document, so a tool window missing from the line is one that did not stand on the desktop. A second assertion holds that the drag out of the first creator lands one tool window as large as the one its click opened. Four pictures show the products as a person sees them: the plots drawn in their windows, the maps in their grey, the palettes, the node, the three kinds of window, the eight toolbars, the snippets window, the note about windows and the document that took none of them.",
    "provenance": "Written 2026-12-26 for the toolbar rosters arc (the unification survey's section 5a) as the test that holds the products fixed while the twenty-five creator classes become rows of a table. Its expected lines and pictures were taken on the tree before that change.",
    "tags": [
        "macro",
        "toolbar",
        "creator",
        "drag"
    ],
    "testDuration": 60000
};
