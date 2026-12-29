// A PLANT of the one-order-of-undo plan: a copied text starts with nothing to undo, yet the first state it keeps makes
// the ORIGINAL's history its own, so what is typed in the copy and taken back there is a step of the original too
// (a history shared by reference, where a copy must start one of its own)
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['StringWdgt', 'UndoHistory'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    var fullCopy = StringWdgt.prototype.fullCopy;
    StringWdgt.prototype.fullCopy = function () { var copy = fullCopy.apply(this, arguments); copy.plantedOriginal = this; return copy; };
    var push = StringWdgt.prototype.pushUndoState;
    StringWdgt.prototype.pushUndoState = function () {
      var original = this.plantedOriginal;
      if (original && !original.destroyed && !this._history) {
        if (!original._history) original._history = new UndoHistory(StringWdgt.MAXIMUM_STEP_BYTES);
        this._history = original._history;
      }
      return push.apply(this, arguments);
    };
    console.log('PLANT installed: u1-a-copys-typing-lands-in-the-originals-history.js');
  }, 2);
})();
