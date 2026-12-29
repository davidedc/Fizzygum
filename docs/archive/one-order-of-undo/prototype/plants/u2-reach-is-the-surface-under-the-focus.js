// A PLANT of the one-order-of-undo plan: the reach is the focus and the surface under it alone, as before the arc (the absence of ruling 1)
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['UndoHistory'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    UndoHistory.keepersInReachOf = function (aWdgt) { var found = []; var surface = aWdgt.surfaceTakingMarksOnMe(); if (surface) found.push(surface); if (aWdgt.undoStamp && found.indexOf(aWdgt) < 0) found.push(aWdgt); return found; };
    console.log('PLANT installed: u2-reach-is-the-surface-under-the-focus.js');
  }, 2);
})();
