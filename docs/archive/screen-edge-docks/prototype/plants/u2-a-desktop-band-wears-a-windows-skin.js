// A PLANT (screen-edge docks plan, unit 2): a band at the desktop's edge is not internal: it wears a window's skin.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-desktop-band-wears-a-windows-skin.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var F = FrameWdgt.prototype, orig = F.isInternal;
      if (typeof orig !== 'function') throw new Error('no isInternal');
      F.isInternal = function () { return (this.parent === world) ? false : orig.apply(this, arguments); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
