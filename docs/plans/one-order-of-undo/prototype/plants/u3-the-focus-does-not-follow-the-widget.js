// A PLANT of the one-order-of-undo plan: an undo that takes a widget to its other surface leaves the focus where it was
// (on the island that turned it, which went with the change of plane), so the next undo or redo key reaches nothing
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['PanelWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    var swap = PanelWdgt.prototype._swapHolderOfNoSettle;
    PanelWdgt.prototype._swapHolderOfNoSettle = function (step, back) {
      world._setEditorFocusNoSettle = function () {};
      try { return swap.call(this, step, back); } finally { delete world._setEditorFocusNoSettle; }
    };
    console.log('PLANT installed: u3-the-focus-does-not-follow-the-widget.js');
  }, 2);
})();
