// A PLANT (screen-edge docks plan, unit 2): a dock at the desktop's edge and a lift out of it are recorded as moves.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-dock-is-a-step-of-the-desktops-undo.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    // a method run with the docks' `holds` answering no
    var holdsNothingIn = function (owner, name) {
      var orig = owner[name];
      if (typeof orig !== 'function') throw new Error('no ' + name);
      owner[name] = function () {
        var E = EdgeDocks.prototype, holds = E.holds;
        E.holds = function () { return false; };
        try { return orig.apply(this, arguments); } finally { E.holds = holds; }
      };
    };
    try {
      holdsNothingIn(PanelWdgt, 'standingOf');
      holdsNothingIn(PanelWdgt, 'noteGestureEnded');
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
