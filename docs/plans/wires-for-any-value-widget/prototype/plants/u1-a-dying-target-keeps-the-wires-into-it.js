// A PLANT (wires-for-any-value-widget plan, unit 1): the engine cuts no wire into a widget being destroyed.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
// rig: scripts/graph-liveness-headless.js
;(function () {
  var NAME = 'u1-a-dying-target-keeps-the-wires-into-it.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof DataflowEngine.prototype.severWiresIntoDyingNode !== 'function') throw new Error('no severWiresIntoDyingNode');
      DataflowEngine.prototype.severWiresIntoDyingNode = function () {};
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
