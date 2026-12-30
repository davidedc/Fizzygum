// A PLANT (screen-edge docks plan, unit 3): a band lifted out by its strip forgets the extent it arrived with.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u3-a-lift-leaves-at-the-bands-shape.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var F = FrameWdgt.prototype, orig = F._beforeBeingGrabbed;
      if (!F.hasOwnProperty('_beforeBeingGrabbed')) throw new Error('no _beforeBeingGrabbed of FrameWdgt\'s own');
      F._beforeBeingGrabbed = function () { var r = orig.apply(this, arguments); this._extentBeforeTheBand = undefined; return r; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
