// A PLANT of the one-order-of-undo plan: a focus that keeps steps of its own (a panel selected on a page) is asked
// before the page it stands on, so its own newest step is taken in place of the newest step in its reach
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['WorldWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    var subject = WorldWdgt.prototype._historySubject;
    WorldWdgt.prototype._historySubject = function (hostWindow, back) {
      if (!this.caret) {
        var focus = this.editableEditorFocus(hostWindow);
        if (focus && focus.undoStamp && (back ? focus.undoStamp() : focus.redoStamp()) != null) return focus;
      }
      return subject.call(this, hostWindow, back);
    };
    console.log('PLANT installed: u2-a-keeper-in-focus-is-asked-first.js');
  }, 2);
})();
