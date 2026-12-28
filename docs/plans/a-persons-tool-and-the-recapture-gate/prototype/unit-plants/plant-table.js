'use strict';
// THE PLANTS OF UNIT U1.
// A row: [plant (a file beside this one, without .js), the test that must notice it, words of the claim that must
// fail, extra runner flags]
const NEW = 'SystemTest_macroAPersonsWidgetIsShownSmallAndNamedInItsCell', WRAPPED = 'SystemTest_macroToolCellAddedToAToolPanelIsNotWrappedAgain';
const SIZE = 'SystemTest_macroToolCellHandsOutOneSizeHoweverTaken', REFUSED = 'SystemTest_macroRefusedToolCopyIsNotCarried';
module.exports = {
  u1: [
    ['u1-persons-widget-is-squeezed', NEW, 'each widget keeps its own size in its cell'],
    ['u1-persons-widget-is-squeezed', SIZE, 'it keeps its own size in its cell'],
    ['u1-a-turned-widget-is-cut', NEW, 'a turned one is shown by the box it shows in'],
    ['u1-a-long-line-is-a-hair', NEW, 'never as a hair'],
    ['u1-a-small-widget-is-enlarged', NEW, 'each is shown at the scale that fits it'],
    ['u1-no-name-from-the-row', NEW, "each cell's hover words say which widget it holds"],
    ['u1-a-turned-widget-is-named-by-its-frame', NEW, "each cell's hover words say which widget it holds"],
    ['u1-overflow-row-pictures-the-widget-re-laid', NEW, 'image_2'],
    ['u1-a-cell-keeps-a-frame-that-left', WRAPPED, 'the frame that shows its tool small gone'],
    ['u1-persons-tool-gets-no-lid', REFUSED, 'the person is told why'],
  ],
};
