// A PLANT (screen-edge docks plan, unit 1): a side's bands are listed in the order of the host's children, their rank ignored.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-side-lists-its-bands-as-its-children-stand.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = EdgeDocks.prototype;
      if (typeof E.framesAt !== 'function') throw new Error('no framesAt');
      E.framesAt = function (side) { return this.host.children.filter(function (c) { return c.layoutSpec && c.layoutSpec.isEdgeDock && c.layoutSpec.isEdgeDock() && c.layoutSpec.side === side; }); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
