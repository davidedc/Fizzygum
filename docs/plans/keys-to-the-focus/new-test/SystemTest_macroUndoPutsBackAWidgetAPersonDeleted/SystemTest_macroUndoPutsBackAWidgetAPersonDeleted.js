// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroUndoPutsBackAWidgetAPersonDeleted;

SystemTest_macroUndoPutsBackAWidgetAPersonDeleted = {
    "timeRecorded": "2026-12-26T00:00:00.000Z",
    "description": "Macro test: a widget a person deletes from a slide comes back at Cmd+Z where it stood, behind what it stood behind, and goes again at Shift+Cmd+Z; on a page resized since, it comes back where its record says; a turned one comes back turned; a window standing on the page comes back whether its menu, its content's menu or its bar's button closed it; a program's close, a window on the desktop and a document's flow make no step; a deleted widget that is destroyed is a step no more.",
    "intent": "Verify that a person's close of a widget is a step of the surface the widget stood on. The widget menu's Delete, Close on a window and a window's bar's close button all end in Widget.closeAsAStep (a menu or a prompt still mid-gesture excepted, which its close destroys), which asks the surface that keeps the widget's steps (SurfaceHistory.surfaceKeepingStepsOf, PanelWdgt.keepsStepsOf) to take it off (PanelWdgt._removeAsAStepNoSettle): the removal is the newest step of that surface's history (SurfaceHistory.recordRemoved), keeping the whole place the widget stood at, and the surface becomes the editor focus, so the undo keys act on it next. The undo puts the widget back as the surface kept it (its box, the record a slide's page keeps of it, its turn, its depth), and the redo sends it to the bin again: the made step's mirror. Where no surface keeps the step (a document's flow, a window standing on the desktop) the close is a program's close, the focus stays, and a program's own close records nothing anywhere.",
    "scenario": "Open a Slides window (840 x 640 at (20, 40)) with its toolbar docked; hold no tool. Drag A (blue) out of the toolbar's cell to page point (260, 200) and B (red) to (380, 270), over A's corner. Choose Delete from A's own menu; press Cmd+Z, take image_0; press Shift+Cmd+Z, then Cmd+Z. Delete A again, make the window 200 wider and 160 taller by its grip, press Cmd+Z. Delete B, press Cmd+Z. Drag C (green) to page point (760, 180), turn it 20 degrees by a program, delete it by its menu, press Cmd+Z. Put a small window on the page by a program; close it by its menu's Close, by its content's Delete and, after a click on the bare desktop, by its bar's button, pressing Cmd+Z after each; take image_1. Close B by a program. Open a window on the desktop and close it by its menu. Open a Docs window, drop a rectangle in its flow and delete it by its menu. Drag D out of the cell onto the bare desktop, delete it by its menu, press Cmd+Z; open the desktop's own menu and close it as a person's close does; delete D again and destroy it.",
    "assertions": "Fixture: the page is empty, in edit mode, with nothing to undo. (1) After Delete, A rests in the bin, B stands, the page is the focus and what an undo acts on; Cmd+Z puts A back in its box with its record, behind B, and B never left; image_0 shows A under B's corner again; Shift+Cmd+Z sends A to the bin and Cmd+Z brings it back. (2) Deleted before a resize of the window, A comes back with the record it had, in the box the larger page grants from it; B, deleted after the resize, comes back with the box and record read before its delete, in front of A. (3) C, turned, comes back with its corners on the screen where they were, in front of A and B. (4) The window on the page rests in the bin after each of the three closes, the page the focus (after the bar's button too, pressed while the desktop was the focus), and Cmd+Z puts it back in its box in front of all; image_1 shows the page with all four. (5) A program's close of B leaves the page's step to redo standing; a window on the desktop closed by its menu is no step of the desktop, which is not the focus; a rectangle deleted from a document's flow rests in the bin with nothing for an undo to act on and Cmd+Z left to the browser. (6) D deleted from the desktop is a step of the desktop, which is the focus; Cmd+Z puts it back in its box, its delete left to redo; the desktop's menu closed as a person closes is destroyed, rests nowhere and is no step (the redo still stands); D deleted again and destroyed leaves the desktop nothing to undo or redo. At the end the world holds no window and no rectangle, and the bin nothing.",
    "provenance": "Authored 2026-12-26 for unit U2 of the plan that keys go to the focus and an undo takes back a delete (Fizzygum/docs/archive/keys-to-the-focus/keys-to-the-focus-plan.md): before it a delete was no step, so Cmd+Z after the menu's Delete took back the newest widget made and left the deleted one in the bin. Every expected value is derived from the test's own acts: a box, a record, an order or corners read before the delete the undo must take back. High-level: the windows' spots and the page points are authored, not significant; the page is found by the window's workpiece, the cell by the tool it holds, each menu row by its label.",
    "tags": [
        "macro",
        "PanelWdgt",
        "SurfaceHistory",
        "Widget",
        "FrameWdgt",
        "StretchablePanelWdgt",
        "WorldWdgt",
        "SlideWdgt",
        "SlidesToolbarWdgt",
        "DocumentWdgt",
        "RectangleWdgt",
        "drag",
        "resize",
        "keyboard",
        "menu",
        "undo",
        "assertion"
    ],
    "testDuration": 120000
};
