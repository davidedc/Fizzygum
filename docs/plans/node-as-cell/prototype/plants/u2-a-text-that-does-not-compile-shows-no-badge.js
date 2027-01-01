// A PLANT (node-as-cell plan, unit 2): a formula whose text does not compile answers nothing when asked its value, not its #SYNTAX error (a cell reads the error at its commit; only a node asks).
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-text-that-does-not-compile-shows-no-badge.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Formula === 'undefined' || typeof FormulaError === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Formula.prototype.valueFor !== 'function') throw new Error('no Formula.prototype.valueFor');
      var valueFor = Formula.prototype.valueFor;
      Formula.prototype.valueFor = function (scope, clientValueOf) {
        if (this.compiledFn == null) return undefined;
        return valueFor.call(this, scope, clientValueOf);
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
