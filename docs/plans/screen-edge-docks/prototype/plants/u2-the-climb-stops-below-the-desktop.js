// A PLANT (screen-edge docks plan, unit 2): the hand's climb for a dock offer never asks the desktop.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-the-climb-stops-below-the-desktop.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var A = ActivePointerWdgt.prototype, orig = A._dockBandUnderPointerFor;
      if (typeof orig !== 'function') throw new Error('no _dockBandUnderPointerFor');
      A._dockBandUnderPointerFor = function () { var found = orig.apply(this, arguments); return (found && found.host === world) ? undefined : found; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
