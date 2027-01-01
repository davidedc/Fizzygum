// A PLANT (node-as-cell plan, unit 1): a holder's commit drops no edge of the formula it held: removeReferenceEdgesInto does nothing.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-commit-keeps-the-old-formulas-edges.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof DataflowEngine === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof DataflowEngine.prototype.removeReferenceEdgesInto !== 'function') throw new Error('no DataflowEngine.prototype.removeReferenceEdgesInto');
      DataflowEngine.prototype.removeReferenceEdgesInto = function () {};
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
