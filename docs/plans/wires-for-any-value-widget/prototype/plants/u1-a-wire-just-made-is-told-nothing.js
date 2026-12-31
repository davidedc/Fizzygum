// A PLANT (wires-for-any-value-widget plan, unit 1): every widget has its own offer for a wire just made, an empty one, so none tells its value at once.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-wire-just-made-is-told-nothing.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Wiring.prototype.wireTo !== 'function') throw new Error('no wireTo');
      if (Widget.prototype.reactToTargetConnection !== undefined) throw new Error('Widget has a reactToTargetConnection');
      Widget.prototype.reactToTargetConnection = function () {};
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
