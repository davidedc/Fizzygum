// A PLANT of the one-order-of-undo plan: a widget carried out of the bin is no step of the surface it lands on
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['PanelWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    var ended = PanelWdgt.noteGestureEnded; PanelWdgt.noteGestureEnded = function (stood) { if (stood && stood.rested) return; return ended.call(this, stood); };
    console.log('PLANT installed: u3-a-widget-out-of-the-bin-is-not-made.js');
  }, 2);
})();
