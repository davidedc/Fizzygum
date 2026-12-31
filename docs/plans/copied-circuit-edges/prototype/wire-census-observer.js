// wire-census-observer.js — an OBSERVER (it changes nothing a test can see), run on the tree BEFORE the plan and on
// two prototypes of it (its HELD-TO-THE-NEXT-PASS branch reads a field of one of them, _wireProducersHeld, which the
// base tree and the plan as shipped do not have: there it never fires): where the engine's wire edges are derived
// from a widget's wire list, where a needed derivation is skipped, and what a joining subtree brings undeclared.
// Rides run-all-headless.js's audit rail (the head joined in front: scripts/lib/audit-head.js); one LAYOUTAUDIT line
// per event, bucketed per test.
//   DERIVED by=<fire|_addWire|unwireFrom|…>   ensureWireEdges found the index differing from the list, and reconciled
//   SKIPPED-MID-DRAIN by=…                    the same difference met during a drain, where ensureWireEdges returns at once
//   PRUNED                                    a wire onto a destroyed target dropped at a fire
//   JOIN-UNDECLARED                           after an add into the world: widgets of the subtree whose wire list the
//                                             index does not mirror (what a join-time derivation would declare)
(function () {
  'use strict';
  var H = window.__auditHead;
  if (!H) { console.error('AUDIT_HEAD_MISSING: wire-census-observer.js needs the audit head joined in front of it'); return; }
  var installed = false, current = null, callers = [];
  function top() { return callers.length ? callers[callers.length - 1] : 'other'; }
  function install() {
    if (installed) return true;
    var W = window.Wiring, E = window.DataflowEngine, WW = window.WorldWdgt, Wd = window.Widget, world = window.world;
    if (!(W && W.prototype && E && E.prototype && WW && WW.prototype && Wd && Wd.prototype && world && world.dataflow)) return false;
    installed = true;
    // THE INVARIANT, sampled at the end of every cycle: how many widgets of the world (and of what the hand holds)
    // hold a wire list the index does not mirror. The most seen while a test played, and of which classes, is said
    // as the test ends (UNMIRRORED-MOST), under that test's own marker.
    var most = 0, mostClasses = {}, cyclesSampled = 0;
    function sample(w) {
      var n = 0, classes = {};
      function visit(each) { if (each.wires && !w.dataflow._wireEdgesMatch(each, each.wires)) { n++; var c = each.constructor.name; classes[c] = (classes[c] || 0) + 1; } }
      w.forAllChildrenBottomToTop(visit);
      if (w.hand) w.hand.forAllChildrenBottomToTop(visit);
      cyclesSampled++;
      if (n > most) { most = n; mostClasses = classes; }
    }
    function nameNow(w) { try { return (w.automator && w.automator.player && w.automator.player.currentlyPlayingTestName) ? w.automator.player.currentlyPlayingTestName() : null; } catch (e) { return null; } }
    var origCycle = WW.prototype.doOneCycle;
    WW.prototype.doOneCycle = function () {
      try {
        var now = nameNow(this);
        if (current && now !== current) { console.log('LAYOUTAUDIT WIRECENSUS UNMIRRORED-MOST n=' + most + ' cycles=' + cyclesSampled + ' classes=' + JSON.stringify(mostClasses)); most = 0; mostClasses = {}; cyclesSampled = 0; }
        var tn = H.testStarted(this, current); if (tn) current = tn;
      } catch (e) {}
      var r = origCycle.apply(this, arguments);
      try { if (current && window.world === this) sample(this); } catch (e) {}
      return r;
    };
    ['fire', '_addWire', 'unwireFrom', 'toggleFiresPerEventOfWire', 'declareEdges'].forEach(function (name) {
      var orig = W.prototype[name];
      if (typeof orig !== 'function') return;
      W.prototype[name] = function () { callers.push(name); try { return orig.apply(this, arguments); } finally { callers.pop(); } };
    });
    var origEnsure = E.prototype.ensureWireEdges;
    E.prototype.ensureWireEdges = function (producer, wires) {
      var differs = false;
      try { differs = !this._wireEdgesMatch(producer, wires); } catch (e) {}
      var held = !!(this._wireProducersHeld) && this._walkingAPass;
      if (differs) {
        var orphan = '?';
        try { orphan = producer.isOrphan ? producer.isOrphan() : 'n/a'; } catch (e) {}
        console.log('LAYOUTAUDIT WIRECENSUS ' + (held ? 'HELD-TO-THE-NEXT-PASS' : (this._recalculatingDataflow && !this._wireProducersHeld ? 'SKIPPED-MID-DRAIN' : 'DERIVED')) + ' by=' + top() +
          ' class=' + producer.constructor.name + ' wires=' + (wires ? wires.length : 0) + ' orphan=' + orphan);
      }
      return origEnsure.apply(this, arguments);
    };
    var origPrune = W.prototype._pruneWiresOntoDestroyedTargets;
    W.prototype._pruneWiresOntoDestroyedTargets = function () {
      var ws = this.widget.wires, n = 0;
      if (ws) for (var i = 0; i < ws.length; i++) if (ws[i].target && ws[i].target.destroyed) n++;
      if (n) console.log('LAYOUTAUDIT WIRECENSUS PRUNED by=' + top() + ' class=' + this.widget.constructor.name + ' n=' + n);
      return origPrune.apply(this, arguments);
    };
    var origAdd = Wd.prototype._addNoSettle;
    Wd.prototype._addNoSettle = function (aWdgt) {
      var r = origAdd.apply(this, arguments);
      try {
        var w = window.world;
        if (r && aWdgt && !aWdgt.isOrphan()) {
          var visited = 0, withWires = 0, undeclared = 0, classes = {};
          aWdgt.forAllChildrenBottomToTop(function (each) {
            visited++;
            if (each.wires) {
              withWires++;
              if (!w.dataflow._wireEdgesMatch(each, each.wires)) { undeclared++; var c = each.constructor.name; classes[c] = (classes[c] || 0) + 1; }
            }
          });
          if (withWires) console.log('LAYOUTAUDIT WIRECENSUS JOIN root=' + aWdgt.constructor.name + ' visited=' + visited + ' withWires=' + withWires +
            ' undeclared=' + undeclared + ' midDrain=' + (!!w.dataflow._recalculatingDataflow) + ' classes=' + JSON.stringify(classes));
        }
      } catch (e) {}
      return r;
    };
    console.log('LAYOUTAUDIT installed wireCensus=1');
    return true;
  }
  function poll() { if (!install()) requestAnimationFrame(poll); }
  requestAnimationFrame(poll);
})();
