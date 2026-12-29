// A PLANT of the one-order-of-undo plan: the page of every widget is the desktop, whatever window it stands in (the reach climbs past the window's edge)
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['UndoHistory'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    UndoHistory.pageOf = function () { return world; };
    console.log('PLANT installed: u2-the-reach-climbs-past-the-windows-edge.js');
  }, 2);
})();
