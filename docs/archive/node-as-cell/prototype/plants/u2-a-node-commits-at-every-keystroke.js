// A PLANT (node-as-cell plan, unit 2): a node commits the text of its box at each change, the caret in the box or not.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-node-commits-at-every-keystroke.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype.textContentModified !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.textContentModified'); if (typeof CalculatingPatchNodeWdgt.prototype._takeTextAsFormula !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype._takeTextAsFormula');
      CalculatingPatchNodeWdgt.prototype.textContentModified = function () {
        if (this._formula != null && this._formula.source === this.textWidget.text) return;
        this._takeTextAsFormula();
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
