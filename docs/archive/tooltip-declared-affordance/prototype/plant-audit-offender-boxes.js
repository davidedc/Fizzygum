// plant-audit-offender-boxes.js -- an INSTRUMENT for run-paint-audit.js's --prelude= rail, for a whole-suite run: for
// EVERY test the audit finds not paint-truthful it says how many pixels a full repaint changed, the box they lie in,
// whether text was still settling at the read (the screenshot gate's own answer), and what the atlas-delay prelude
// has done when it rides along (window.__atlasFuzz). Every 40th check it says how far the run is and the same of
// the atlas delays, so a run with no offender still shows the delays were live. It changes nothing the audit judges.
// Lines open `PAINT-AUDIT OFFENDER-OR-NOT`, which the audit's runner relays.
;(function () {
  var timer = setInterval(function () {
    if (typeof AutomatorPlayer === 'undefined' || typeof WorldWdgt === 'undefined') return;
    clearInterval(timer);
    var P = AutomatorPlayer.prototype, checks = 0;
    var fuzz = function () {
      var f = window.__atlasFuzz;
      if (!f) return 'none';
      var said = 'patched=' + f.patched + ' delayedLoads=' + f.delayedLoads + ' maxMs=' + f.maxMs;
      if (f.testsPlaced !== undefined) said += ' testsPlaced=' + f.testsPlaced + ' releasedByAGate=' + f.releasedByAGate + ' gaveUp=' + f.gaveUp;
      return said;
    };
    var check = P._checkPaintTruthfulness;
    P._checkPaintTruthfulness = function () {
      var shots = [], realShot = world.fullRenderCanvasAsItAppearsOnScreen;
      var dirtyAtRead = typeof window.swCanvasAnyTextDirty === 'function' ? window.swCanvasAnyTextDirty() : 'n/a';
      world.fullRenderCanvasAsItAppearsOnScreen = function () { var s = realShot.apply(this, arguments); shots.push(s); return s; };
      var result;
      try { result = check.apply(this, arguments); } finally { delete world.fullRenderCanvasAsItAppearsOnScreen; }
      checks++;
      if (!result.truthful) {
        var detail = { test: this.currentlyPlayingTestName(), differing: result.differingPixels, textDirtyAtRead: dirtyAtRead, fuzz: fuzz() };
        if (shots.length === 2 && shots[0].width === shots[1].width && shots[0].height === shots[1].height) {
          var a = shots[0], b = shots[1];
          var pa = new Uint32Array(a.data.buffer, a.data.byteOffset, a.data.length / 4);
          var pb = new Uint32Array(b.data.buffer, b.data.byteOffset, b.data.length / 4);
          var x0 = 1e9, y0 = 1e9, x1 = -1, y1 = -1;
          for (var i = 0; i < pa.length; i++) {
            if (pa[i] === pb[i]) continue;
            var x = i % a.width, y = Math.floor(i / a.width);
            if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y;
          }
          detail.box = '(' + x0 + ',' + y0 + ')-(' + x1 + ',' + y1 + ')';
        }
        console.log('PAINT-AUDIT OFFENDER-OR-NOT DETAIL ' + JSON.stringify(detail));
      }
      if (checks % 40 === 0) console.log('PAINT-AUDIT OFFENDER-OR-NOT NOTE checks=' + checks + ' atlasFuzz ' + fuzz());
      return result;
    };
    console.log('OFFENDER_BOXES_PLANT installed');
  }, 5);
})();
