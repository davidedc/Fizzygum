// A PLANT (screen-edge docks plan, unit 2): in script mode the toolkit moves a band at the desktop's edge by moveTo, as a window.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
// flags: --drive=script
;(function () {
  var NAME = 'u2-the-toolkit-moves-a-desktop-band-by-script.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || typeof MacroToolkit === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var M = MacroToolkit.prototype, orig = M.dragWindowByTitleBy_InputEvents;
      if (typeof orig !== 'function') throw new Error('no dragWindowByTitleBy_InputEvents');
      M.dragWindowByTitleBy_InputEvents = function () {
        var F = FrameWdgt.prototype, dockHost = F.dockHost;
        F.dockHost = function () { return (this.parent === world) ? undefined : dockHost.apply(this, arguments); };
        try { return orig.apply(this, arguments); } finally { F.dockHost = dockHost; }
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
