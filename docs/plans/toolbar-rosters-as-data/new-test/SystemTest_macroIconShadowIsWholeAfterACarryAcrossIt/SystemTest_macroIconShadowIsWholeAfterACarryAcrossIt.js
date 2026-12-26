// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt;

SystemTest_macroIconShadowIsWholeAfterACarryAcrossIt = {
    "timeRecorded": "2026-12-26T00:00:00.000Z",
    "description": "An icon's shadow on the desktop is the same picture whichever part of it is repainted: a map carried across another map leaves that map's shadow whole.",
    "intent": "An icon's art sets its own colours, so its shadow is painted from a black silhouette of the art, made for each repaint (Appearance._paintDamagedAreaAsBlackSilhouette). The silhouette is rasterised from the widget's own corner whatever part of the widget the repaint covers, so each of its pixels has one answer. Rasterised from the corner of the repainted part instead, a pixel whose edge runs through its centre came out one way under one repaint and the other way under the next, and the screen kept whichever came last: a shadow no whole repaint would paint.",
    "scenario": "Open a floating Dashboards toolbar. Drag its world map creator out onto the desktop and stand the map at the place the steps are measured for. Press its USA map creator and carry the USA map across the world map in five awaited steps, then release it clear of the world map. Park the pointer and take a picture.",
    "assertions": "The world map stands where the fixture expects it (the steps are places of the carried map over that place). The USA map stands on the desktop, clear of the world map. image_1 shows the toolbar and the two maps over their shadows. The screen then equals a whole repaint of itself (the paint-truthfulness capstone).",
    "provenance": "Written 2026-12-26 for the toolbar-rosters-as-data plan (survey 5a), whose test of every creator first showed the fault: a world map's shadow at (833, 492) painted or not from run to run after a USA map was dragged across it. On the tree before the fix this test's capstone fails with one differing pixel at that place.",
    "tags": [
        "macro",
        "shadow",
        "icon",
        "paint",
        "drag"
    ],
    "testDuration": 20000
};
