// A CENSUS, not a gate: which tests of the suite begin a stroke on a drawing shown at another size than its
// grid's, or in an ink that is not opaque. Those are the strokes the plan's P6 changes what is LEFT by (a
// mark's picture stamped: resampled on a scaled drawing, within 1 to 3 levels in a half-transparent ink).
//   cd Fizzygum-tests && node scripts/run-all-headless.js \
//     --audit-prelude=$PWD/.scratch/marks-as-widgets/census-strokes-prelude.js --audit-echo > /tmp/census.log 2>&1
//   grep -o 'MARKCENSUS .*' /tmp/census.log | grep -c .                        (every stroke the suite laid)
//   grep -o 'MARKCENSUS .*' /tmp/census.log | grep -v 'scaled=0 alpha=1$'      (the strokes P6 changes)
// It wraps PaintTool.strokeOpensAt (every stroke of every tool, by the pointer or by a call) once the class is
// in the page, and prints one line a stroke, with the test playing, the tool, whether the drawing shows at
// another size than its grid's, and the alpha of the tool's ink. An ink a tool's body hands a verb itself is
// not the tool's ink: find those by a scan of the macro sources.
(function () {
  'use strict';
  var done = false, strokes = 0;
  function install() {
    var PT = window.PaintTool;
    if (done || !PT || !PT.prototype || !PT.prototype.strokeOpensAt) return;
    done = true;
    var original = PT.prototype.strokeOpensAt;
    PT.prototype.strokeOpensAt = function () {
      try {
        strokes++;
        var canvas = this.surface && this.surface.underlyingCanvasWdgt;
        var player = window.world && world.automator && world.automator.player;
        var test = player && player.currentlyPlayingTestName ? player.currentlyPlayingTestName() : 'none';
        var ink = this.ink ? this.ink() : undefined;
        var alpha = ink && typeof ink._a === 'number' ? ink._a : 1;
        var scaled = canvas ? !canvas.extent().equals(canvas.drawingExtent()) : false;
        console.log('LAYOUTAUDIT MARKCENSUS ' + test + ' ' + this.constructor.name + (canvas ? '' : ' NO-DRAWING') + ' scaled=' + (scaled ? 1 : 0) + ' alpha=' + alpha +
          (scaled ? ' grid=' + canvas.drawingExtent().toString() + ' shown=' + canvas.extent().toString() : ''));
      } catch (e) { console.log('LAYOUTAUDIT MARKCENSUS-ERROR ' + e); }
      return original.apply(this, arguments);
    };
    console.log('LAYOUTAUDIT installed markcensus');
  }
  var timer = setInterval(function () { install(); if (done) clearInterval(timer); }, 2);
})();
