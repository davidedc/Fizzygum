// A PLANT (screen-edge docks plan, unit 2): the desktop's icons are not moved by the shift of the room's corner.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-icons-do-not-follow-the-rooms-corner.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var W = WorldWdgt.prototype, orig = W._reLayoutDesktop;
      if (typeof orig !== 'function') throw new Error('no _reLayoutDesktop');
      W._reLayoutDesktop = function () { this._workAreaLaidOut = this.workArea(); return orig.apply(this, arguments); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
