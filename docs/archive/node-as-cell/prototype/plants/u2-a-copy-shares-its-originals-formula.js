// A PLANT (node-as-cell plan, unit 2): a copy of a node carries its original's formula: the formula is no copy transient.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-copy-shares-its-originals-formula.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!Array.isArray(CalculatingPatchNodeWdgt.copyTransients) || CalculatingPatchNodeWdgt.copyTransients.indexOf('_formula') < 0) throw new Error('_formula is no copy transient of the node');
      CalculatingPatchNodeWdgt.copyTransients = [];
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
