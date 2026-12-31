// A PLANT (wires-for-any-value-widget plan, unit 1): a tracking wire declares no edge from its target back to its widget.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
// tests: SystemTest_macroSliderPromotedToFollowAScrollPanel SystemTest_macroBindTwoSlidersAndUnbind
;(function () {
  var NAME = 'u1-a-tracking-wire-declares-no-edge-back.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Wiring.prototype.ensureTrackingEdges !== 'function') throw new Error('no ensureTrackingEdges');
      Wiring.prototype.ensureTrackingEdges = function () {};
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
