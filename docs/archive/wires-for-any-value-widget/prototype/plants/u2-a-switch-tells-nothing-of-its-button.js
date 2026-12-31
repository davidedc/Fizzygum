// A PLANT (wires-for-any-value-widget plan, unit 2): a switch whose button changes tells the dataflow nothing.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-switch-tells-nothing-of-its-button.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof SwitchButtonWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var set = SwitchButtonWdgt.prototype._setToggleStateNoSettle;
      if (typeof set !== 'function') throw new Error('no _setToggleStateNoSettle');
      if (SwitchButtonWdgt.prototype.producesPinKind !== 'numerical') throw new Error('a switch produces ' + SwitchButtonWdgt.prototype.producesPinKind);
      SwitchButtonWdgt.prototype._setToggleStateNoSettle = function () {
        this.wiring = function () { return { fire: function () {} }; };
        try { return set.apply(this, arguments); } finally { delete this.wiring; }
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
