// A PLANT of the one-order-of-undo plan: a moved step can be taken though the other of its two surfaces shows nowhere
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['PanelWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    var can = PanelWdgt.prototype._stepCanBeTaken;
    PanelWdgt.prototype._stepCanBeTaken = function (step, back) {
      if (step.kind !== 'moved') return can.call(this, step, back);
      return !step.widget.destroyed && step.widget._parentThroughIslands() === step.on;
    };
    console.log('PLANT installed: u3-a-step-is-taken-though-its-other-surface-does-not-show.js');
  }, 2);
})();
