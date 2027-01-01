// A PLANT (node-as-cell plan, unit 2): a text whose edit ends tells nobody: noteEditEnded does not ask whether its content was modified.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-the-end-of-an-edit-tells-nobody.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof TextWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof TextWdgt.prototype.noteEditEnded !== 'function') throw new Error('no TextWdgt.prototype.noteEditEnded'); if (typeof TextWdgt.prototype.checkIfTextContentWasModifiedFromTextAtStart !== 'function') throw new Error('no TextWdgt.prototype.checkIfTextContentWasModifiedFromTextAtStart');
      var noteEditEnded = TextWdgt.prototype.noteEditEnded;
      TextWdgt.prototype.noteEditEnded = function () {
        this.checkIfTextContentWasModifiedFromTextAtStart = function () {};
        try { return noteEditEnded.apply(this, arguments); } finally { delete this.checkIfTextContentWasModifiedFromTextAtStart; }
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
