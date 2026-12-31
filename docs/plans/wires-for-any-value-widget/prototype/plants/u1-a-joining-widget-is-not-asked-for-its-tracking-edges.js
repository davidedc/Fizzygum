// A PLANT (wires-for-any-value-widget plan, unit 1): a widget joining the world is not asked to declare its tracking edges.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
// rig: scripts/serialization-roundtrip-headless.js
;(function () {
  var NAME = 'u1-a-joining-widget-is-not-asked-for-its-tracking-edges.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Wiring.prototype.ensureTrackingEdges !== 'function') throw new Error('no ensureTrackingEdges');
      var add = Widget.prototype._addNoSettle;
      if (typeof add !== 'function') throw new Error('no _addNoSettle');
      Widget.prototype._addNoSettle = function () {
        var kept = Wiring.prototype.ensureTrackingEdges; Wiring.prototype.ensureTrackingEdges = function () {};
        try { return add.apply(this, arguments); } finally { Wiring.prototype.ensureTrackingEdges = kept; }
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
