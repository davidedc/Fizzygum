// A PLANT of the one-order-of-undo plan: a move between two surfaces is told to the surface left alone
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['PanelWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    var tell = PanelWdgt.prototype.noteWidgetMovedBetween; PanelWdgt.prototype.noteWidgetMovedBetween = function (step) { if (step.kept.surface === this) tell.call(this, step); };
    console.log('PLANT installed: u3-only-the-surface-left-keeps-the-move.js');
  }, 2);
})();
