// A PLANT (node-as-cell plan, unit 2): a formula that says nothing empties the node's output, so what the node drives loses its last value.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-formula-saying-nothing-empties-the-output.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype.recalculateOutput !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.recalculateOutput'); if (typeof CalculatingPatchNodeWdgt.prototype.formulaInForce !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.formulaInForce');
      CalculatingPatchNodeWdgt.prototype.recalculateOutput = function () {
        var self = this, formula = this.formulaInForce();
        var value = formula.valueFor(this, function (inputName) { return self['input' + inputName[2]]; });
        this.outputTextAreaText._setTextConnector(value != null ? value + '' : '');
        if (formula.error == null) this.output = value;
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
