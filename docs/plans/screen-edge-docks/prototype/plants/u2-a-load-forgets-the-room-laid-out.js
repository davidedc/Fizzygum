// A PLANT (screen-edge docks plan, unit 2): a load does not record the room the restored desktop is laid out by.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-load-forgets-the-room-laid-out.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var W = WorldWdgt.prototype, orig = W._attachSnapshotChildrenNoSettle;
      if (typeof orig !== 'function') throw new Error('no _attachSnapshotChildrenNoSettle');
      W._attachSnapshotChildrenNoSettle = function () { var r = orig.apply(this, arguments); this._workAreaLaidOut = undefined; return r; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
