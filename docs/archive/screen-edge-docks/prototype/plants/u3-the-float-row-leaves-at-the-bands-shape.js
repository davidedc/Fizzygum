// A PLANT (screen-edge docks plan, unit 3): a band floated out by its row forgets the extent it arrived with.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u3-the-float-row-leaves-at-the-bands-shape.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var F = FrameWdgt.prototype, orig = F.floatOutOfDock;
      if (typeof orig !== 'function') throw new Error('no floatOutOfDock');
      F.floatOutOfDock = function () { var spec = this._myEdgeDockSpec(); if (spec) spec.extentAtArrival = undefined; return orig.apply(this, arguments); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
