// A PLANT (node-as-cell plan, unit 2): a node's commit drops the edges of the formula it held and declares none of the new one's.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-nodes-commit-declares-no-time-edge.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype._takeTextAsFormula !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype._takeTextAsFormula'); if (typeof CalculatingPatchNodeWdgt.prototype.updateTarget !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.updateTarget');
      CalculatingPatchNodeWdgt.prototype._takeTextAsFormula = function () {
        this._formula = new Formula(this.textWidget.text, CalculatingPatchNodeWdgt.inputNameScan());
        if (!this.isOrphan()) world.dataflow.removeReferenceEdgesInto(this);
        this.updateTarget();
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
