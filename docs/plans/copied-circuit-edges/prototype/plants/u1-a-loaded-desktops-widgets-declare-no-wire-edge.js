// A PLANT (copied-circuit-edges plan, unit 1): the widgets of a loaded desktop join it declaring their tracking edges only (WorldWdgt._attachSnapshotChildrenNoSettle).
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-loaded-desktops-widgets-declare-no-wire-edge.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof DataflowEngine === 'undefined' || typeof FileLoading === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Wiring.prototype.declareEdges !== 'function' || typeof Wiring.prototype._ensureTrackingEdges !== 'function' || typeof Wiring.prototype._pruneWiresOntoDestroyedTargets !== 'function') throw new Error('no declareEdges, _ensureTrackingEdges or _pruneWiresOntoDestroyedTargets');
      var attach = WorldWdgt.prototype._attachSnapshotChildrenNoSettle;
      if (typeof attach !== 'function') throw new Error('no _attachSnapshotChildrenNoSettle');
      WorldWdgt.prototype._attachSnapshotChildrenNoSettle = function () {
        var kept = Wiring.prototype.declareEdges; Wiring.prototype.declareEdges = function () { this._ensureTrackingEdges(); };
        try { return attach.apply(this, arguments); } finally { Wiring.prototype.declareEdges = kept; }
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
