// A PLANT (screen-edge docks plan, unit 1): a window's mode engages every dock, viewing too (the answer of a plain box).
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-windows-mode-engages-every-dock.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!FrameWdgt.prototype.hasOwnProperty('engagesEveryEdgeDock')) throw new Error('no engagesEveryEdgeDock of FrameWdgt\'s own');
      FrameWdgt.prototype.engagesEveryEdgeDock = function () { return true; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
