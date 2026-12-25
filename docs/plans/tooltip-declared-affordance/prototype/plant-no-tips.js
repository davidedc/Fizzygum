// CENSUS PLANT: no tooltip is ever raised by a hover. The tests that fail under it are the tests in which a tip shows
// (in a picture) or is read (by a claim) today, on the path a playing test takes (the tip at the hover's entry).
;(function () {
  var t = setInterval(function () {
    if (typeof ToolTipWdgt === 'undefined' || typeof ToolTipWdgt.createInAWhileIfHandStillContainedInWidget !== 'function') return;
    clearInterval(t);
    ToolTipWdgt.createInAWhileIfHandStillContainedInWidget = function () {};
    console.log('TOOLTIP_PLANT installed: no-tips');
  }, 5);
})();
