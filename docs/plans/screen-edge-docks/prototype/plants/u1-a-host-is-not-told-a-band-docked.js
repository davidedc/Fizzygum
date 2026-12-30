// A PLANT (screen-edge docks plan, unit 1): a window is not told that a band docked on it.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-host-is-not-told-a-band-docked.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!FrameWdgt.prototype.hasOwnProperty('noteBandDocked')) throw new Error('no noteBandDocked of FrameWdgt\'s own');
      FrameWdgt.prototype.noteBandDocked = function () {};
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
