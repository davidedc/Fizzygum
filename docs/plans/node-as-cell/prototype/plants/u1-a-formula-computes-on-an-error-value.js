// A PLANT (node-as-cell plan, unit 1): a formula runs even when a name it reads is worth an error: no error is handed on before it runs.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-formula-computes-on-an-error-value.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Formula === 'undefined' || typeof FormulaError === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Formula.prototype.valueFor !== 'function') throw new Error('no Formula.prototype.valueFor'); if (typeof Formula.prototype._valueOfBoundName !== 'function') throw new Error('no Formula.prototype._valueOfBoundName');
      Formula.prototype.valueFor = function (scope, clientValueOf) {
        var self = this;
        if (this.compiledFn == null) return this.error;
        return this.compiledFn.apply(scope, this.boundNames.map(function (name) { return self._valueOfBoundName(name, clientValueOf); }));
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
