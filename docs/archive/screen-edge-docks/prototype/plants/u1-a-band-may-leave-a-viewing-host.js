// A PLANT (screen-edge docks plan, unit 1): a band may leave its slot whatever its host's mode.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-band-may-leave-a-viewing-host.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = EdgeDocks.prototype;
      if (typeof E.letsLeave !== 'function') throw new Error('no letsLeave');
      E.letsLeave = function (aWdgt) { return this.holds(aWdgt); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
