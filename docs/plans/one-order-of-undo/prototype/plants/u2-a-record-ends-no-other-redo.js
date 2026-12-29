// A PLANT of the one-order-of-undo plan: a step recorded leaves what the other keepers in its reach kept for redo
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['UndoHistory'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    UndoHistory.endRedosAround = function () {};
    console.log('PLANT installed: u2-a-record-ends-no-other-redo.js');
  }, 2);
})();
