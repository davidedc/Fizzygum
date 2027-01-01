// A PLANT (node-as-cell plan, unit 1): a holder's commit drops every edge into its node, a wire's too: removeReferenceEdgesInto spares nothing.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-commit-cuts-every-edge-into-its-node.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof DataflowEngine === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof DataflowEngine.prototype.removeReferenceEdgesInto !== 'function') throw new Error('no DataflowEngine.prototype.removeReferenceEdgesInto'); if (typeof DataflowEngine.prototype._removeEdgesInto !== 'function') throw new Error('no DataflowEngine.prototype._removeEdgesInto');
      DataflowEngine.prototype.removeReferenceEdgesInto = function (consumer) { this._removeEdgesInto(consumer); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
