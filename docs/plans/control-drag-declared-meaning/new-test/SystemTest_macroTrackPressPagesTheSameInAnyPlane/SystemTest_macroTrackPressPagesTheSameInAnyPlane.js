// HIGH-LEVEL "macro" SystemTest (the new style). Its per-test semantics are the mandatory
// `intent` / `scenario` / `assertions` / `provenance` string fields below; HOW macro tests
// work in general is documented on AutomatorPlayer._startTheTestsMacro.
var SystemTest_macroTrackPressPagesTheSameInAnyPlane;

SystemTest_macroTrackPressPagesTheSameInAnyPlane = {
    "timeRecorded": "2026-12-25T00:00:00.000Z",
    "description": "Macro test: a press on a scroll bar's track pages its document to the same place whatever plane the bar stands in: the desktop's, a turned island's, or a scrolled document's.",
    "intent": "Pin how the hand measures a drag that begins away from the pointer (ActivePointerWdgt.nonFloatDragWdgtFarAwayToHere, asked by SliderWdgt.pressBegan at a press on a track): from the press point in the bar's own plane, as the bar was handed it. A point mapped a second time is the same point only where the bar's plane is the screen's, so on a turned island or inside a scrolled pane the button would land away from the pointer and the content page to another place.",
    "scenario": "Build the same overflowing document four times, in two pairs: upright on the desktop and turned 30 degrees (it stands on an island); inside an outer document at rest and inside an outer document scrolled by 40. Press each one's vertical scroll bar on its track, 60% along.",
    "assertions": "Premises: the turned document's parent is a TransformFrameWdgt, the outer documents' scrolls are 0 and 40, no document is paged before its press, and the two documents of each pair scroll over the same range. After the presses: the upright document is paged (scroll > 0) and the turned one is paged to the same place within a hundredth of the range (a turned bar's press point falls between two pixels of its track; a press measured in another plane differs by many); the inner document at rest is paged and the inner document of the scrolled outer one is paged to exactly the same scroll; the outer documents' scrolls are still 0 and 40. image_1: the four documents, each paged.",
    "provenance": "Authored 2026-12-25 for the control-drag plan (Fizzygum/docs/archive/control-drag-declared-meaning/control-drag-declared-meaning-plan.md, U1). Measured before the change: at a press on its track a bar's button landed 75px from the press on a document turned 30 degrees and 65px from it, held at the track's end, inside a document scrolled by 180 (the press point, already in the bar's plane, was mapped again by the button's drag handler), and no test pressed a track off the desktop's plane. The assertions compare where the documents are paged to, which is what a person sees on both pointers; where the button stands after the release is not the same under a mouse and under a finger (an assertion on its centre failed under a finger on the upright document too).",
    "tags": [
        "macro",
        "SliderWdgt",
        "SliderButtonWdgt",
        "ViewportWdgt",
        "DocumentViewportWdgt",
        "TransformFrameWdgt",
        "ActivePointerWdgt",
        "affineTransforms",
        "scroll",
        "scrollbar",
        "nonFloatDrag"
    ],
    "testDuration": 15000
};
