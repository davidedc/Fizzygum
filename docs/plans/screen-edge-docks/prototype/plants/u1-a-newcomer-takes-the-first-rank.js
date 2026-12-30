// A PLANT (screen-edge docks plan, unit 1): a frame docking takes the rank before every band of its side, never the one past them.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-newcomer-takes-the-first-rank.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = EdgeDocks.prototype;
      if (typeof E._rankJoining !== 'function') throw new Error('no _rankJoining');
      E._rankJoining = function (side, aFrame) { var least = 0; this.framesAt(side).forEach(function (f) { if (f !== aFrame) least = Math.min(least, f.layoutSpec.rank); }); return least - 1; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
