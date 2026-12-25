// plant-atlas-lands-before-stop.js -- a PLANT for run-paint-audit.js's --prelude= rail, on today's build or any other:
// it places the landing of the glyph atlas SystemTest_macroIconYieldsOffItsPicture asks for (the "B" of its bold
// button, typed at a size no other test types) in ONE chosen gap between two cycles, as a loaded machine can:
//   - the atlases that test asks for are not sent for when asked (the button types its placeholder box);
//   - K cycles after the cycle in which the test's last click raised the button, they are sent for, and no cycle
//     runs until they have landed (a starved page: frames come, the world does not cycle);
//   - the framework is told of them TOGETHER, once the last has landed, each by its own promise, so its refresh is
//     asked of the next frame as ever. (Told one by one, a refresh between two landings marks the button for a
//     repaint that the audit's own frame completion then paints: the placement would depend on the machine.)
// What the audit then reads at the test's stop is the framework's own order of things, with the landing moved.
// K = 0 below places it in the frame before the test's stop, the one gap that matters to the audit; K = 1 places it
// a cycle later (on a build without the audit's wait the test has stopped by then). The second half of this file is
// the instrument that prints what the audit's check then read: one `PAINT-AUDIT OFFENDER-OR-NOT DETAIL` line.
;(function () {
  var K = 0;
  var TEST = 'SystemTest_macroIconYieldsOffItsPicture';
  var plantLog = window.__plantLog = ['K=' + K];
  var say = function (s) { plantLog.push(Math.round(performance.now()) + 'ms ' + s); };
  var timer = setInterval(function () {
    var bt = window.SWCanvas && window.SWCanvas.fonts && window.SWCanvas.fonts._raw && window.SWCanvas.fonts._raw.BitmapText;
    if (!bt || typeof bt.loadFont !== 'function' || typeof WorldWdgt === 'undefined' || typeof Widget === 'undefined' ||
        typeof AutomatorPlayer === 'undefined') return;
    clearInterval(timer);
    var playingTheTest = function () {
      return typeof aTestIsPlaying === 'function' && aTestIsPlaying() && world.automator.player.currentlyPlayingTestName() === TEST;
    };
    var held = [], cycles = 0, raisedAtCycle, sent = false, holding = false, skipped = 0;
    var load = bt.loadFont.bind(bt);
    bt.loadFont = function (id, opts) {
      if (!playingTheTest() || sent) return load(id, opts);
      say('held the asking for ' + id + ' at cycle ' + cycles);
      return new Promise(function (res, rej) { held.push({ id: id, opts: opts, res: res, rej: rej }); });
    };
    var raise = Widget.prototype.bringToForeground;
    Widget.prototype.bringToForeground = function () {
      if (playingTheTest() && this.constructor.name === 'BoldButtonWdgt') { raisedAtCycle = cycles; say('the button raised in cycle ' + cycles); }
      return raise.apply(this, arguments);
    };
    var start = AutomatorPlayer.prototype.startTestPlaying;
    AutomatorPlayer.prototype.startTestPlaying = function () { var r = start.apply(this, arguments); cycles = 0; raisedAtCycle = undefined; return r; };
    var stop = AutomatorPlayer.prototype.stopTestPlaying;
    AutomatorPlayer.prototype.stopTestPlaying = function () {
      if (this.currentlyPlayingTestName() === TEST) say('the test stops in cycle ' + cycles + ', ' + skipped + ' frame(s) having come with no cycle');
      return stop.apply(this, arguments);
    };
    var cycle = WorldWdgt.prototype.doOneCycle;
    WorldWdgt.prototype.doOneCycle = function () {
      if (holding) { skipped++; return; }
      cycles++;
      var r = cycle.apply(this, arguments);
      if (raisedAtCycle !== undefined && !sent && cycles >= raisedAtCycle + K && playingTheTest()) {
        sent = true;
        if (!held.length) { say('no atlas was asked for by this test: nothing to place'); return r; }
        holding = true;
        var left = held.length, tellings = [];
        var landed = function () {
          if (--left) return;
          tellings.forEach(function (tell) { tell(); });
          holding = false; say('all landed, the framework told of them together, the world cycles again');
        };
        say('sent for ' + held.length + ' atlas(es) after cycle ' + cycles);
        held.forEach(function (h) {
          load(h.id, h.opts).then(function (v) { say('landed ' + h.id + ' has=' + bt.hasAtlas(h.id)); tellings.push(function () { h.res(v); }); landed(); },
                                  function (e) { say('failed ' + h.id); tellings.push(function () { h.rej(e); }); landed(); });
        });
        setTimeout(function () { if (holding) { holding = false; say('GAVE UP after 5 s: the atlases never landed'); } }, 5000);
      }
      return r;
    };
    console.log('ATLAS_PLANT installed K=' + K);
  }, 5);
})();
// plant-audit-detail.js -- an INSTRUMENT for run-paint-audit.js's --prelude= rail, on today's build or on one that
// carries the declared tooltip. It changes nothing the audit judges: for the test named in DETAIL_FOR it says, at the
// audit's check, how many pixels a full repaint changed, the box they lie in, a few of them before and after, what
// stands on the world, where the pointer is and what it is over, the tooltip's state, and the test's events as they
// came (pointer moves, presses, tips made and gone, cycles), each stamped with the page's real time.
// One line, opening `PAINT-AUDIT OFFENDER-OR-NOT DETAIL`, which the audit's runner relays (it relays every console
// line naming an offender).
;(function () {
  var DETAIL_FOR = 'SystemTest_macroIconYieldsOffItsPicture';
  var timer = setInterval(function () {
    if (typeof AutomatorPlayer === 'undefined' || typeof WorldWdgt === 'undefined' || typeof ToolTipWdgt === 'undefined' ||
        typeof ActivePointerWdgt === 'undefined') return;
    clearInterval(timer);
    var log = [], cycles = 0;
    var note = function (s) { log.push(Math.round(performance.now()) + 'ms c' + cycles + ' ' + s); if (log.length > 300) log.shift(); };
    var wrap = function (proto, name, before, after) {
      var real = proto[name];
      if (typeof real !== 'function') return false;
      proto[name] = function () {
        var held = before ? before.apply(this, arguments) : undefined;
        var r = real.apply(this, arguments);
        if (after) after.call(this, held, r, arguments);
        return r;
      };
      return true;
    };
    var P = AutomatorPlayer.prototype, W = WorldWdgt.prototype, H = ActivePointerWdgt.prototype;
    wrap(P, 'startTestPlaying', function () { log = []; cycles = 0; });
    wrap(W, 'doOneCycle', function () { cycles++; });
    var tipWords = function (t) { return t ? JSON.stringify(String(t.contents).slice(0, 30)) : 'none'; };
    // the declared tooltip (the edits)
    wrap(W, 'reconcileToolTip', function () { return this.toolTipWdgt; }, function (had) {
      if (this.toolTipWdgt && this.toolTipWdgt !== had) note('TIP_MADE ' + tipWords(this.toolTipWdgt) + ' eventTime=' + Math.round(WorldWdgt.timeOfEventBeingProcessed));
      if (had && this.toolTipWdgt !== had) note('TIP_GONE');
    });
    wrap(H, 'spendToolTipStay', function () { note('SPEND declared=' + (world.toolTipDeclared ? 'yes' : 'no')); });
    // today's tooltip
    wrap(ToolTipWdgt.prototype, 'openAt', function () { note('TIP_OPENAT ' + tipWords(this)); });
    wrap(H, 'destroyToolTips', function () { var n = this.toolTipsList ? (this.toolTipsList.size != null ? this.toolTipsList.size : this.toolTipsList.length) : '?'; if (n) note('TIPS_DESTROYED n=' + n); });
    // a run of moves within one cycle is one entry: where it began, where it stands, how many
    var run;
    wrap(H, 'processPointerMove', function () { return this.position().toString(); }, function (was) {
      var last = log[log.length - 1];
      if (run && run.cycle === cycles && last === run.entry) { log.pop(); run.n++; }
      else run = { cycle: cycles, from: was, n: 1 };
      note('MOVES x' + run.n + ' ' + run.from + '->' + this.position().toString() + ' eventTime=' + Math.round(WorldWdgt.timeOfEventBeingProcessed));
      run.entry = log[log.length - 1];
    });
    wrap(H, 'processPointerDown', function () { note('DOWN at ' + this.position().toString()); });
    wrap(H, 'processPointerUp', function () { note('UP at ' + this.position().toString()); });
    if (typeof MacroToolkit !== 'undefined') {
      wrap(MacroToolkit.prototype, '_whatAPressDoesAt', function (place) { note('SCRIPT_PRESS at ' + place.toString()); });
    }
    wrap(Widget.prototype, 'bringToForeground', function () { note('RAISE ' + this.constructor.name); });
    wrap(Widget.prototype, 'hoverEntered', null, null);

    // every glyph atlas asked for, and when the framework learns it landed
    var bt = window.SWCanvas && window.SWCanvas.fonts && window.SWCanvas.fonts._raw && window.SWCanvas.fonts._raw.BitmapText;
    if (bt && typeof bt.loadFont === 'function') {
      var load = bt.loadFont;
      bt.loadFont = function (id) {
        note('ATLAS_ASKED ' + id);
        var p = load.apply(this, arguments);
        p.then(function () { note('ATLAS_LANDED ' + id + ' has=' + bt.hasAtlas(id)); }, function () { note('ATLAS_FAILED ' + id); });
        return p;
      };
    } else note('NO BitmapText.loadFont to watch');

    var check = P._checkPaintTruthfulness;
    P._checkPaintTruthfulness = function () {
      var name = this.currentlyPlayingTestName();
      if (name !== DETAIL_FOR) return check.apply(this, arguments);
      var shots = [], realShot = world.fullRenderCanvasAsItAppearsOnScreen;
      world.fullRenderCanvasAsItAppearsOnScreen = function () { var s = realShot.apply(this, arguments); shots.push(s); return s; };
      var pendingBefore = (world._damagedRects || world.damagedRects || world.brokenRects || []).length;
      var result;
      try { result = check.apply(this, arguments); } finally { delete world.fullRenderCanvasAsItAppearsOnScreen; }
      var detail = { test: name, truthful: result.truthful, differing: result.differingPixels, pendingBefore: pendingBefore };
      if (shots.length === 2 && !result.truthful) {
        var a = shots[0], b = shots[1];
        detail.sizes = [a.width + 'x' + a.height, b.width + 'x' + b.height];
        if (a.width === b.width && a.height === b.height) {
          var pa = new Uint32Array(a.data.buffer, a.data.byteOffset, a.data.length / 4);
          var pb = new Uint32Array(b.data.buffer, b.data.byteOffset, b.data.length / 4);
          var x0 = 1e9, y0 = 1e9, x1 = -1, y1 = -1, samples = [];
          var hex = function (v) { return ('00000000' + (v >>> 0).toString(16)).slice(-8); };   // little-endian ABGR
          for (var i = 0; i < pa.length; i++) {
            if (pa[i] === pb[i]) continue;
            var x = i % a.width, y = Math.floor(i / a.width);
            if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y;
            if (samples.length < 8 && (samples.length === 0 || i % 37 === 0)) samples.push('(' + x + ',' + y + ') ' + hex(pa[i]) + '->' + hex(pb[i]));
          }
          detail.box = '(' + x0 + ',' + y0 + ')-(' + x1 + ',' + y1 + ')';
          detail.samplesAbgrBeforeAfter = samples;
        }
      }
      var box = function (w) { try { return w.constructor.name + '@' + w.boundingBox().toString() + (w.destroyed ? ' DESTROYED' : ''); } catch (e) { return w.constructor.name + '@?'; } };
      detail.children = world.children.map(box);
      var hand = world.hand;
      detail.hand = hand.position().toString();
      var over = []; hand.mouseOverList.forEach(function (w) { over.push(w.constructor.name); });
      detail.over = over;
      detail.eventTime = Math.round(WorldWdgt.timeOfEventBeingProcessed);
      detail.tipWdgt = world.toolTipWdgt ? box(world.toolTipWdgt) + ' parent=' + (world.toolTipWdgt.parent ? world.toolTipWdgt.parent.constructor.name : 'none') : (('toolTipWdgt' in world) ? 'none' : 'n/a');
      detail.tipDeclared = world.toolTipDeclared ? world.toolTipDeclared.host.constructor.name : 'none';
      var stay = hand._toolTipStay;
      detail.stay = stay ? { host: stay.host.constructor.name, restingAt: stay.restingAt.toString(), restingSince: Math.round(stay.restingSince), rested: stay.rested, spent: stay.spent } : 'none';
      if (hand.toolTipsList) detail.tipsListed = hand.toolTipsList.size != null ? hand.toolTipsList.size : hand.toolTipsList.length;
      detail.textDirty = typeof window.swCanvasAnyTextDirty === 'function' ? window.swCanvasAnyTextDirty() : 'n/a';
      detail.plant = window.__plantLog || 'none';
      detail.events = log.slice();
      console.log('PAINT-AUDIT OFFENDER-OR-NOT DETAIL ' + JSON.stringify(detail));
      return result;
    };
    console.log('AUDIT_DETAIL_PLANT installed');
  }, 5);
})();
