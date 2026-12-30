// A PLANT (screen-edge docks plan, unit 1): the box shown for a frame about to dock is the side's offer strip, not the band the dock would make.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-the-preview-is-not-the-band-a-dock-makes.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = EdgeDocks.prototype;
      if (typeof E.boxIfDocked !== 'function') throw new Error('no boxIfDocked');
      E.boxIfDocked = function (aFrame, side) { return this.offerBoxAt(side); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
