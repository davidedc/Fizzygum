// A PLANT of the one-order-of-undo plan: the redo asks the undo's subject, as before the arc
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['WorldWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    var core = WorldWdgt.prototype._historySubject; WorldWdgt.prototype._historySubject = function (hostWindow) { return core.call(this, hostWindow, true); };
    console.log('PLANT installed: u2-the-redo-asks-the-undos-subject.js');
  }, 2);
})();
