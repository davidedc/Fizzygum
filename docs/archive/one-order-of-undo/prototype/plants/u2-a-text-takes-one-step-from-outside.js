// A PLANT of the one-order-of-undo plan: a text asked from outside takes one step, as before the arc (the absence of ruling 2)
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['StringWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    StringWdgt.prototype._takeAnEdit = function (back) { return back ? this.takeStateBack() : this.takeStateAgain(); };
    console.log('PLANT installed: u2-a-text-takes-one-step-from-outside.js');
  }, 2);
})();
