// A PLANT (screen-edge docks plan, unit 2): the desktop is not laid out again when a band leaves it.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-band-leaving-does-not-lay-the-desktop-out.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!WorldWdgt.prototype.hasOwnProperty('_reactToChildRemoved')) throw new Error('no _reactToChildRemoved of the world\'s own');
      delete WorldWdgt.prototype._reactToChildRemoved;
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
