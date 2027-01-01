// A PLANT (node-as-cell plan, unit 2): a node's commit declares its formula's edges wherever the node is, in the world or not.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-an-orphan-nodes-commit-declares-its-edges.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype._takeTextAsFormula !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype._takeTextAsFormula'); if (typeof CalculatingPatchNodeWdgt.prototype.updateTarget !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.updateTarget');
      CalculatingPatchNodeWdgt.prototype._takeTextAsFormula = function () {
        this._formula = new Formula(this.textWidget.text, CalculatingPatchNodeWdgt.inputNameScan());
        world.dataflow.removeReferenceEdgesInto(this); this._formula.declareTimeEdgesInto(this, world.dataflow);
        this.updateTarget();
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
