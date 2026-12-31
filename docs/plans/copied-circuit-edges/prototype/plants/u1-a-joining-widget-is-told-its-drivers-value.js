// A PLANT (copied-circuit-edges plan, unit 1): a widget joining the world with wires the engine did not know offers its value down them, as a wire just made by a verb is offered it.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-joining-widget-is-told-its-drivers-value.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof DataflowEngine === 'undefined' || typeof FileLoading === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Wiring.prototype.declareEdges !== 'function' || typeof Wiring.prototype._ensureTrackingEdges !== 'function' || typeof Wiring.prototype._pruneWiresOntoDestroyedTargets !== 'function') throw new Error('no declareEdges, _ensureTrackingEdges or _pruneWiresOntoDestroyedTargets');
      var declare = Wiring.prototype.declareEdges;
      Wiring.prototype.declareEdges = function () {
        var me = this, w = this.widget, unknown = !!w.wires && !world.dataflow._wireEdgesMatch(w, w.wires), plain = !!w.wires && w.wires.some(function (wire) { return !wire.tracks; });
        declare.call(this);
        if (unknown && plain) world.dataflow.duringWireConnection(function () { me.fire(); });
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
