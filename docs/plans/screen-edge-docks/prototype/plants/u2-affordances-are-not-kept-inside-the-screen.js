// A PLANT (screen-edge docks plan, unit 2): a drag affordance stands below or above what the hand carries, unclamped.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-affordances-are-not-kept-inside-the-screen.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof WorldWdgt.prototype.dragAffordancePlaceBy !== 'function') throw new Error('no dragAffordancePlaceBy');
      WorldWdgt.prototype.dragAffordancePlaceBy = function (box, extent) {
        var below = new Point(box.left(), box.bottom() + 6), above = new Point(box.left(), box.top() - 6 - extent.y);
        return (below.y + extent.y > this.bottom()) ? above : below;
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
