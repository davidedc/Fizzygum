// THE PLAN'S UNIT P5b AS A PAGE PLANT: "a drawing redraws what it shows only when its painting changed", put
// into a booted page with no source change, in the shape the unit gives it (plan §4.6): a class-level
// `_shownIsStale: true`, a private `_paintingChanged()`, every writer of the painting marking what the drawing
// shows stale, a new front buffer marking it too, and the redraw of the painting guarded on the flag. The flag
// joins both transient lists, as the unit says.
// What it is for: the suite played with the rule IN FORCE, so "P5b moves no picture" is measured:
//   cd Fizzygum-tests && node scripts/run-all-headless.js \
//     --audit-prelude=$PWD/.scratch/marks-as-widgets/p5b-rule-plant-prelude.js --audit-echo > .scratch/marks-as-widgets/out/p5b-rule.log 2>&1
//   grep -c 'installed p5brule-less-the-undo' .scratch/marks-as-widgets/out/p5b-rule.log       (every shard)
//   grep -o 'P5BRULE COUNT .*' .scratch/marks-as-widgets/out/p5b-rule.log        (sum kept=: the rule was live)
// and, with the observer on top (it finds `_paintingChanged` in the page and judges the page's own flag):
//   node scripts/run-all-headless.js --prelude=$PWD/.scratch/marks-as-widgets/p5b-rule-plant-prelude.js \
//     --audit-prelude=$PWD/.scratch/marks-as-widgets/shown-truth-prelude.js --audit-echo
// A wrapper marks before the writer's own body runs, where the unit's edit marks inside it: the same flag by
// the time anything paints.
(function () {
  'use strict';
  var WRITERS = ['getContextForPainting', '_takeDrawingSizeNoSettle', 'cancelStep', '_createNewFrontFacingBuffer'];
  var done = false, kept = 0, redrawn = 0, lastTest;
  window.__P5B_PLANT = 'coming';
  function testName() {
    var player = window.world && world.automator && world.automator.player;
    return player && player.currentlyPlayingTestName ? player.currentlyPlayingTestName() : 'none';
  }
  function say() {
    if (kept || redrawn) console.log('LAYOUTAUDIT P5BRULE COUNT ' + (lastTest || 'none') + ' kept=' + kept + ' redrawn=' + redrawn);
    kept = 0; redrawn = 0;
  }
  function install() {
    var SC = window.StretchableCanvasWdgt;
    if (done || !SC || !SC.prototype || !SC.prototype._createRefreshOrGetBackBuffer) return;
    done = true;
    var C = SC.prototype;
    C._shownIsStale = true;
    C._paintingChanged = function () { this._shownIsStale = true; return this._changed(); };
    ['serializationTransients', 'copyTransients'].forEach(function (list) {
      if (Array.isArray(SC[list]) && Object.prototype.hasOwnProperty.call(SC, list)) SC[list].push('_shownIsStale');
      else console.log('LAYOUTAUDIT P5BRULE-ERROR no own list ' + list);
    });
    WRITERS.forEach(function (name) {
      var original = C[name];
      if (typeof original !== 'function') { console.log('LAYOUTAUDIT P5BRULE-ERROR no method ' + name); return; }
      C[name] = function () { this._shownIsStale = true; return original.apply(this, arguments); };
    });
    var refresh = C._createRefreshOrGetBackBuffer;
    C._createRefreshOrGetBackBuffer = function () {
      var test = testName();
      if (test !== lastTest) { say(); lastTest = test; }
      if (this.backBuffer && this.anythingPaintedYet && this._shownIsStale === false) {
        kept++;
        return this.backBuffer;   // nothing touched, the context's transform included
      }
      redrawn++;
      var answer = refresh.call(this);
      if (this.anythingPaintedYet) this._shownIsStale = false;
      return answer;
    };
    setInterval(say, 2000);
    window.__P5B_PLANT = 'in';
    console.log('LAYOUTAUDIT installed p5brule-less-the-undo');
  }
  var timer = setInterval(function () { install(); if (done) clearInterval(timer); }, 2);
})();
