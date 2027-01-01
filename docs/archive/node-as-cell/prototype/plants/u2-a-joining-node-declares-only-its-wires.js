// A PLANT (node-as-cell plan, unit 2): a node that joins the world declares its wires' edges and none of its formula's.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-joining-node-declares-only-its-wires.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || typeof Widget === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype._declareDataflowEdges !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype._declareDataflowEdges');
      if (!Object.prototype.hasOwnProperty.call(CalculatingPatchNodeWdgt.prototype, '_declareDataflowEdges')) throw new Error('the node has no _declareDataflowEdges of its own');
      delete CalculatingPatchNodeWdgt.prototype._declareDataflowEdges;
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
