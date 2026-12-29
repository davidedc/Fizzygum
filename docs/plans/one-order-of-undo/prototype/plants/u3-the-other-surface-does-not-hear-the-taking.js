// A PLANT of the one-order-of-undo plan: a moved step taken on one surface stays on its side on the other
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['PanelWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    PanelWdgt.prototype.noteStepTakenElsewhere = function () {};
    console.log('PLANT installed: u3-the-other-surface-does-not-hear-the-taking.js');
  }, 2);
})();
