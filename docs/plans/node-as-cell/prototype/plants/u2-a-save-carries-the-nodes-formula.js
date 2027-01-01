// A PLANT (node-as-cell plan, unit 2): a save of a node carries its formula: the formula is no serialization transient.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-save-carries-the-nodes-formula.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!Array.isArray(CalculatingPatchNodeWdgt.serializationTransients) || CalculatingPatchNodeWdgt.serializationTransients.indexOf('_formula') < 0) throw new Error('_formula is no serialization transient of the node');
      CalculatingPatchNodeWdgt.serializationTransients = [];
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
