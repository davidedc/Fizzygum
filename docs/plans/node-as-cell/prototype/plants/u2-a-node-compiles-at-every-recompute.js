// A PLANT (node-as-cell plan, unit 2): a node compiles the text of its box each time it computes, as before the plan: no formula is held.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-node-compiles-at-every-recompute.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype.formulaInForce !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.formulaInForce');
      CalculatingPatchNodeWdgt.prototype.formulaInForce = function () {
        return this._formula = new Formula(this.textWidget.text, CalculatingPatchNodeWdgt.inputNameScan());
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
