// A PLANT (node-as-cell plan, unit 2): @ in a node's formula is the world, as before the plan, not the node.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-at-in-a-nodes-formula-is-the-world.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype.recalculateOutput !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.recalculateOutput'); if (typeof CalculatingPatchNodeWdgt.prototype.formulaInForce !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.formulaInForce');
      CalculatingPatchNodeWdgt.prototype.recalculateOutput = function () {
        var self = this, formula = this.formulaInForce();
        var value = formula.valueFor(world, function (inputName) { return self['input' + inputName[2]]; });
        this.outputTextAreaText._setTextConnector(value != null ? value + '' : '');
        if (value != null && formula.error == null) this.output = value;
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
