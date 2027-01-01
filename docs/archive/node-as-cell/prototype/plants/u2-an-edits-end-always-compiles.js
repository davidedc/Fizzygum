// A PLANT (node-as-cell plan, unit 2): a node compiles again at each notice of its box, the text the same or not.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-an-edits-end-always-compiles.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype.textContentModified !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.textContentModified'); if (typeof CalculatingPatchNodeWdgt.prototype._takeTextAsFormula !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype._takeTextAsFormula');
      CalculatingPatchNodeWdgt.prototype.textContentModified = function () {
        if (world.caret != null && world.caret.target === this.textWidget) return;
        this._takeTextAsFormula();
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
