// A PLANT (node-as-cell plan, unit 2): a node whose formula throws shows no #ERR: it does not turn the throw into its own answer.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-thrown-formula-shows-nothing.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype.dataflowNoteError !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype.dataflowNoteError');
      delete CalculatingPatchNodeWdgt.prototype.dataflowNoteError;
      if (typeof CalculatingPatchNodeWdgt.prototype.dataflowNoteError !== 'undefined') throw new Error('dataflowNoteError is inherited too');
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
