// A PLANT (screen-edge docks plan, unit 2): a window's fractional place is read against the desktop's whole box.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-windows-reflow-in-the-whole-desktop.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    // a reader made BLIND to the room: while it runs, the desktop's work area is its whole box
    var blind = function (proto, name) {
      var orig = proto[name];
      if (typeof orig !== 'function') throw new Error('no ' + name);
      proto[name] = function () {
        var W = WorldWdgt.prototype, room = W.workArea;
        W.workArea = function () { return this.bounds; };
        try { return orig.apply(this, arguments); } finally { W.workArea = room; }
      };
    };
    try {
      blind(StretchLayoutSpec.prototype, '_holderBoxOf');
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
