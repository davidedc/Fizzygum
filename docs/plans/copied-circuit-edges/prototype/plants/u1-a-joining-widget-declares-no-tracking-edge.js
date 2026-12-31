// A PLANT (copied-circuit-edges plan, unit 1): a widget joining the world declares its forward edges and no tracking wire's opposite one.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-joining-widget-declares-no-tracking-edge.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof DataflowEngine === 'undefined' || typeof FileLoading === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Wiring.prototype.declareEdges !== 'function' || typeof Wiring.prototype._ensureTrackingEdges !== 'function' || typeof Wiring.prototype._pruneWiresOntoDestroyedTargets !== 'function') throw new Error('no declareEdges, _ensureTrackingEdges or _pruneWiresOntoDestroyedTargets');
      Wiring.prototype.declareEdges = function () { this._pruneWiresOntoDestroyedTargets(); world.dataflow.ensureWireEdges(this.widget, this.widget.wires); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
