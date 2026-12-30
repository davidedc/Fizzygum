// A PLANT (screen-edge docks plan, unit 1): a band moved to another side keeps the rank it had on the side it left.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-re-side-keeps-the-rank-it-had.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = EdgeDocks.prototype, orig = E.reSideNoSettle;
      if (typeof orig !== 'function') throw new Error('no reSideNoSettle');
      E.reSideNoSettle = function (aBand, side) { var rank = aBand.layoutSpec.rank; var r = orig.apply(this, arguments); aBand.layoutSpec.rank = rank; return r; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
