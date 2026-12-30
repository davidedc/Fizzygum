// A PLANT (screen-edge docks plan, unit 2): a toolbar's window is whatever host its frame is docked on, the desktop included.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-toolbox-works-for-the-desktop.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || typeof ToolbarWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var T = ToolbarWdgt.prototype;
      if (typeof T.hostWindow !== 'function') throw new Error('no hostWindow');
      T.hostWindow = function () { return (this.parent && this.parent.dockHost) ? this.parent.dockHost() : undefined; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
