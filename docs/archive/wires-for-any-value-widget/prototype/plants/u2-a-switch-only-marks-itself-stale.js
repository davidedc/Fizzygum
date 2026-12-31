// A PLANT (wires-for-any-value-widget plan, unit 2): a switch whose button changes marks itself stale and fires no wiring.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-switch-only-marks-itself-stale.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof SwitchButtonWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var set = SwitchButtonWdgt.prototype._setToggleStateNoSettle;
      if (typeof set !== 'function') throw new Error('no _setToggleStateNoSettle');
      if (SwitchButtonWdgt.prototype.producesPinKind !== 'numerical') throw new Error('a switch produces ' + SwitchButtonWdgt.prototype.producesPinKind);
      SwitchButtonWdgt.prototype._setToggleStateNoSettle = function () {
        var me = this; this.wiring = function () { return { fire: function () { world.dataflow.markStale(me); } }; };
        try { return set.apply(this, arguments); } finally { delete this.wiring; }
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
