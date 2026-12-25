// plant-gap-and-boxes.js -- plant-atlas-lands-before-every-stop.js and plant-audit-offender-boxes.js in one file (the
// --prelude= rail takes one), with one more line for each test that asked for an atlas while it played
// (`PAINT-AUDIT OFFENDER-OR-NOT ASKS`): which it asked for, which a text gate released, which were placed in the frame
// before its stop, and what the audit said of it.
// plant-atlas-lands-before-every-stop.js -- a PLANT for run-paint-audit.js's --prelude= rail, whole suite, on any build:
// for EVERY test it places the landing of the glyph atlases the test still waits for in the one gap that matters to
// the audit, the frame boundary before the test's stop, as a loaded machine can for one test in many runs:
//   - an atlas asked for while a test plays is not sent for;
//   - whenever the text gate is asked (a screenshot's wait, a macro's own wait for its letters), every atlas held is
//     sent for and lands as ever: so only what a test asks for AFTER its last such wait stays held;
//   - in the cycle the test would stop (its macro done), the stop is not taken: the atlases still held are sent
//     for, no cycle runs until they have landed, and the test stops in the next cycle.
// What the audit reads there is the framework's own order of things (the atlas in memory, the repaint it asks for a
// frame away), with the landing moved. It says what it did through window.__atlasFuzz (delayedLoads = atlases placed
// in a gap), which plant-audit-offender-boxes.js prints.
;(function () {
  var timer = setInterval(function () {
    var bt = window.SWCanvas && window.SWCanvas.fonts && window.SWCanvas.fonts._raw && window.SWCanvas.fonts._raw.BitmapText;
    if (!bt || typeof bt.loadFont !== 'function' || typeof WorldWdgt === 'undefined' || typeof AutomatorPlayer === 'undefined') return;
    clearInterval(timer);
    var state = window.__atlasFuzz = { patched: true, delayedLoads: 0, maxMs: 'the gap before the stop', testsPlaced: 0, releasedByAGate: 0, gaveUp: 0 };
    var held = [], holding = false, placing = false;
    var rec = window.__atlasRec = { asked: [], released: [], placed: [] };
    var load = bt.loadFont.bind(bt);
    var playing = function () { return typeof aTestIsPlaying === 'function' && aTestIsPlaying(); };
    var send = function (then) {
      var batch = held; held = [];
      var left = batch.length;
      if (!left) { if (then) then(); return; }
      // the framework is told of a batch TOGETHER, once its last atlas has landed: told one by one, a refresh between
      // two landings marks the widget for a repaint the audit's own frame completion then paints, and whether a test
      // is exposed would depend on the machine
      var tellings = [];
      var one = function () { if (--left) return; tellings.forEach(function (tell) { tell(); }); if (then) then(); };
      batch.forEach(function (h) { load(h.id, h.opts).then(function (v) { tellings.push(function () { h.res(v); }); one(); }, function (e) { tellings.push(function () { h.rej(e); }); one(); }); });
    };
    bt.loadFont = function (id, opts) {
      if (!playing() || placing) return load(id, opts);
      rec.asked.push(id);
      return new Promise(function (res, rej) { held.push({ id: id, opts: opts, res: res, rej: rej }); });
    };
    var dirty = WorldWdgt.prototype.anyTextDirty;
    WorldWdgt.prototype.anyTextDirty = function () {
      if (held.length && !placing) { state.releasedByAGate += held.length; held.forEach(function (h) { rec.released.push(h.id); }); send(); }
      return dirty.apply(this, arguments);
    };
    var cycle = WorldWdgt.prototype.doOneCycle;
    WorldWdgt.prototype.doOneCycle = function () { if (holding) return; return cycle.apply(this, arguments); };
    var advance = AutomatorPlayer.prototype.advanceTestPlaying;
    AutomatorPlayer.prototype.advanceTestPlaying = function () {
      var macroDone = !(world.macroToolkit && world.macroToolkit.aMacroIsRunning) &&
        this.automator.testStartStep >= AutomatorPlayer.TEST_START_STEPS.length;
      if (macroDone && held.length && !placing) {
        placing = true; holding = true;
        state.testsPlaced++; state.delayedLoads += held.length;
        held.forEach(function (h) { rec.placed.push(h.id); });
        var done = false;
        var release = function () { if (done) return; done = true; holding = false; placing = false; };
        send(release);
        setTimeout(function () { if (!done) { state.gaveUp++; release(); } }, 5000);
        return;
      }
      return advance.apply(this, arguments);
    };
    console.log('GAP_PLANT installed');
  }, 5);
})();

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
      var r = window.__atlasRec;
      if (r && r.asked.length) { console.log('PAINT-AUDIT OFFENDER-OR-NOT ASKS ' + JSON.stringify({ test: this.currentlyPlayingTestName(), truthful: result.truthful, asked: r.asked, released: r.released, placed: r.placed })); r.asked = []; r.released = []; r.placed = []; }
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
