// A PLANT (copied-circuit-edges plan, unit 2): the wire lists held in a pass are declared when the whole drain ends, not as that pass's walk ends, so the pass that walks a new wire's offer finds no edge.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-held-wire-lists-wait-for-the-drains-end.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof DataflowEngine === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = DataflowEngine.prototype;
      if (typeof E._declareHeldWireLists !== 'function' || typeof E.ensureWireEdges !== 'function' || typeof E.removeAllEdgesOf !== 'function' || world.dataflow._walkingAPass !== false || !(world.dataflow._producersWithAHeldWireList instanceof Set)) throw new Error('the engine holds no wire list for a walk\'s end');
      var declare = E._declareHeldWireLists;
      E._declareHeldWireLists = function () { if (this.stalePool.size > 0) return; return declare.apply(this, arguments); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
