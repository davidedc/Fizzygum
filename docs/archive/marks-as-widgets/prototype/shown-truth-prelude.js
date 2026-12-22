// AN OBSERVER, not a gate: is "a drawing redraws what it shows only when its painting changed" (the plan's
// unit P5b) true of everything the suite does? It plays the rule BESIDE the build: each of WRITERS, called
// on a drawing, marks what the drawing shows stale; at every paint of a painted drawing that the rule would
// answer from the kept buffer, the observer keeps the buffer's pixels, lets the drawing redraw as it does
// today, and compares. A difference is a paint the rule would have shown STALE: a writer the list misses.
// The drawing always ends freshly redrawn, so the run's pictures are the build's own and the suite stays green.
//   cd Fizzygum-tests && node scripts/run-all-headless.js \
//     --audit-prelude=$PWD/.scratch/marks-as-widgets/shown-truth-prelude.js --audit-echo > .scratch/marks-as-widgets/out/shown-truth.log 2>&1
//   grep -c 'SHOWNTRUTH STALE' .scratch/marks-as-widgets/out/shown-truth.log        (must be 0)
//   grep -o 'SHOWNTRUTH COUNT .*' .scratch/marks-as-widgets/out/shown-truth.log     (sum kept= and redrawn=)
// Its own proof: a copy of this file with one writer taken out of WRITERS must print STALE lines
// (shown-truth-bite-prelude.js is that copy, less the undo's swap).
// On a build from before the plan the writers are the four places a drawing calls _changed() on itself, and
// the making of a new front buffer: the observer marks at each (BESIDE the build: the rule is not in the page).
// On a page that HAS the rule (P5b landed, or p5b-rule-plant-prelude.js planted it: the drawing answers
// _paintingChanged) the observer wraps no writer and judges the page's own flag, _shownIsStale: at every paint
// the page is about to answer from its kept buffer it keeps those pixels, makes the page redraw, and compares.
// Its `installed` line says which of the two it is doing.
(function () {
  'use strict';
  var WRITERS = ['getContextForPainting', '_swapPixelsWith', '_takeDrawingSizeNoSettle', 'cancelStep', '_createNewFrontFacingBuffer'];
  var done = false, kept = 0, redrawn = 0, stale = 0, said = 0, lastTest;
  function testName() {
    var player = window.world && world.automator && world.automator.player;
    return player && player.currentlyPlayingTestName ? player.currentlyPlayingTestName() : 'none';
  }
  function say() {
    if (kept || redrawn) console.log('LAYOUTAUDIT SHOWNTRUTH COUNT ' + (lastTest || 'none') + ' kept=' + kept + ' redrawn=' + redrawn + ' stale=' + stale);
    kept = 0; redrawn = 0; stale = 0;
  }
  function install() {
    var SC = window.StretchableCanvasWdgt;
    if (done || !SC || !SC.prototype || !SC.prototype._createRefreshOrGetBackBuffer) return;
    if (window.__P5B_PLANT === 'coming') return;   // the plant of the rule first: it is what this judges
    done = true;
    var C = SC.prototype;
    var pageHasTheRule = typeof C._paintingChanged === 'function', FLAG = pageHasTheRule ? '_shownIsStale' : '__shownIsStale';
    if (!pageHasTheRule) WRITERS.forEach(function (name) {
      var original = C[name];
      if (typeof original !== 'function') { console.log('LAYOUTAUDIT SHOWNTRUTH-ERROR no method ' + name); return; }
      C[name] = function () { this.__shownIsStale = true; return original.apply(this, arguments); };
    });
    var refresh = C._createRefreshOrGetBackBuffer;
    C._createRefreshOrGetBackBuffer = function () {
      var test = testName();
      if (test !== lastTest) { say(); lastTest = test; }
      var wouldKeep = !!this.backBuffer && this.anythingPaintedYet && this[FLAG] === false;
      var before;
      try {
        if (wouldKeep) { var canvas = this.backBuffer.canvas; before = new Uint8ClampedArray(this.backBuffer.canvasContext.getImageData(0, 0, canvas.width, canvas.height).data); }
      } catch (e) { console.log('LAYOUTAUDIT SHOWNTRUTH-ERROR ' + e); }
      if (pageHasTheRule && wouldKeep && before) this[FLAG] = true;   // the redraw the kept pixels are compared with
      var answer = refresh.call(this);
      if (!pageHasTheRule) this[FLAG] = false;
      if (!wouldKeep || !before) { redrawn++; return answer; }
      kept++;
      try {
        var now = this.backBuffer.canvas, after = this.backBuffer.canvasContext.getImageData(0, 0, now.width, now.height).data, differ = after.length === before.length ? 0 : -1;
        if (differ === 0) for (var i = 0; i < after.length; i++) if (after[i] !== before[i]) differ++;
        if (differ !== 0) { stale++; if (said++ < 40) console.log('LAYOUTAUDIT SHOWNTRUTH STALE ' + test + ' ' + (differ < 0 ? 'another size' : differ + ' bytes differ')); }
      } catch (e) { console.log('LAYOUTAUDIT SHOWNTRUTH-ERROR ' + e); }
      return answer;
    };
    setInterval(say, 2000);
    console.log('LAYOUTAUDIT installed showntruth ' + (pageHasTheRule ? '(judging the rule the page has)' : '(playing the rule beside the build)'));
  }
  var timer = setInterval(function () { install(); if (done) clearInterval(timer); }, 2);
})();
