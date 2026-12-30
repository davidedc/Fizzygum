// A PLANT (screen-edge docks plan, unit 2): a band at the desktop's edge counts among the desktop's windows.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-band-is-a-top-level-window.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var F = FrameWdgt.prototype;
      if (typeof F.isTopLevelWindow !== 'function') throw new Error('no isTopLevelWindow');
      F.isTopLevelWindow = function () { return this.isPersistent() && this._parentThroughIslands() === world; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
