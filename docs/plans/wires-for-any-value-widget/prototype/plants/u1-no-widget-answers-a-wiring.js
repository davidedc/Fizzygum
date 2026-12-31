// A PLANT (wires-for-any-value-widget plan, unit 1): no widget answers a wiring.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
// tests: SystemTest_scriptWirePinByItsLabel
;(function () {
  var NAME = 'u1-no-widget-answers-a-wiring.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Widget.prototype.wiring !== 'function') throw new Error('no wiring');
      Widget.prototype.wiring = function () { return undefined; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
