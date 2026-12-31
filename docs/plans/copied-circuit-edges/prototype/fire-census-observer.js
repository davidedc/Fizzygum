// fire-census-observer.js — an OBSERVER (it changes nothing a test can see), for the tree of unit 2: is there, anywhere
// in the suite, a fire that the deleted lazy derivation or the deleted prune would have acted on?
// Rides run-all-headless.js's audit rail with the audit head joined in front (scripts/lib/audit-head.js):
//   cd Fizzygum-tests && node scripts/run-all-headless.js \
//     --audit-prelude=$(node scripts/lib/audit-head.js /abs/fire-census-observer.js) --audit-dir=/abs/out
// One LAYOUTAUDIT line per finding, bucketed per test:
//   FIRECENSUS FIRE-UNMIRRORED class=… where=<walk|event> held=<bool> orphan=<bool>
//       a widget fired while the index did not say what its wire list says. held=true inside a walk is the engine's
//       hold doing its work (the list is declared as the walk ends). Anything else is a list a fire used to derive.
//   FIRECENSUS FIRE-PRUNABLE class=… n=… orphan=<bool>
//       a widget fired holding a wire onto a destroyed target: what the deleted prune used to drop.
//   FIRECENSUS UNMIRRORED-AT-CYCLE-END n=… classes=…
//       at the end of a cycle, widgets standing in the world (or in the hand) whose wire list the index does not mirror.
// and, as each test ends, the counts that prove the observer ran:
//   FIRECENSUS COUNTS fires=… firesWithWires=… firesInAWalk=… heldInAWalk=… cycles=…
(function () {
  'use strict';
  var H = window.__auditHead;
  if (!H) { console.error('AUDIT_HEAD_MISSING: fire-census-observer.js needs the audit head joined in front of it'); return; }
  var installed = false, current = null;
  var fires = 0, wired = 0, inWalk = 0, held = 0, cycles = 0;
  function install() {
    if (installed) return true;
    var W = window.Wiring, E = window.DataflowEngine, WW = window.WorldWdgt, world = window.world;
    if (!(W && W.prototype && E && E.prototype && WW && WW.prototype && world && world.dataflow)) return false;
    if (typeof E.prototype._declareHeldWireLists !== 'function' || !(world.dataflow._producersWithAHeldWireList instanceof Set)) {
      console.error('FIRE_CENSUS_NOT_APPLIED: this tree\'s engine holds no wire list for a walk\'s end (the census is unit 2\'s)'); installed = true; return true;
    }
    installed = true;
    function nameNow(w) { try { return (w.automator && w.automator.player && w.automator.player.currentlyPlayingTestName) ? w.automator.player.currentlyPlayingTestName() : null; } catch (e) { return null; } }
    var origCycle = WW.prototype.doOneCycle;
    WW.prototype.doOneCycle = function () {
      try {
        var now = nameNow(this);
        if (current && now !== current) { console.log('LAYOUTAUDIT FIRECENSUS COUNTS fires=' + fires + ' firesWithWires=' + wired + ' firesInAWalk=' + inWalk + ' heldInAWalk=' + held + ' cycles=' + cycles); fires = wired = inWalk = held = cycles = 0; }
        var tn = H.testStarted(this, current); if (tn) current = tn;
      } catch (e) {}
      var r = origCycle.apply(this, arguments);
      try {
        if (current && window.world === this) {
          cycles++;
          var n = 0, classes = {}, D = this.dataflow;
          var visit = function (each) { if (each.wires && !D._wireEdgesMatch(each, each.wires)) { n++; var c = each.constructor.name; classes[c] = (classes[c] || 0) + 1; } };
          this.forAllChildrenBottomToTop(visit);
          if (this.hand) this.hand.forAllChildrenBottomToTop(visit);
          if (n) console.log('LAYOUTAUDIT FIRECENSUS UNMIRRORED-AT-CYCLE-END n=' + n + ' classes=' + JSON.stringify(classes));
        }
      } catch (e) {}
      return r;
    };
    var origFire = W.prototype.fire;
    W.prototype.fire = function () {
      try {
        var w = this.widget, D = window.world.dataflow, ws = w.wires;
        fires++;
        if (ws && ws.length) {
          wired++;
          var walking = D._walkingAPass === true, isHeld = D._producersWithAHeldWireList.has(w);
          if (walking) inWalk++;
          var orphan = '?'; try { orphan = w.isOrphan(); } catch (e) {}
          if (!D._wireEdgesMatch(w, ws)) {
            if (walking && isHeld) held++;
            else console.log('LAYOUTAUDIT FIRECENSUS FIRE-UNMIRRORED class=' + w.constructor.name + ' where=' + (walking ? 'walk' : 'event') + ' held=' + isHeld + ' orphan=' + orphan);
          }
          var dead = 0; for (var i = 0; i < ws.length; i++) if (ws[i].target && ws[i].target.destroyed) dead++;
          if (dead) console.log('LAYOUTAUDIT FIRECENSUS FIRE-PRUNABLE class=' + w.constructor.name + ' n=' + dead + ' orphan=' + orphan);
        }
      } catch (e) { console.log('LAYOUTAUDIT FIRECENSUS OBSERVER-ERROR ' + (e && e.message)); }
      return origFire.apply(this, arguments);
    };
    console.log('LAYOUTAUDIT installed fireCensus=1');
    return true;
  }
  function poll() { if (!install()) requestAnimationFrame(poll); }
  requestAnimationFrame(poll);
})();
