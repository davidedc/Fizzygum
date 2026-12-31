// A PLANT (copied-circuit-edges plan, unit 2): a wire list asked to be mirrored while a pass walks is dropped, not held: the engine as it stood before the plan.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-wire-list-changed-in-a-pass-is-dropped.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof DataflowEngine === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = DataflowEngine.prototype;
      if (typeof E._declareHeldWireLists !== 'function' || typeof E.ensureWireEdges !== 'function' || typeof E.removeAllEdgesOf !== 'function' || world.dataflow._walkingAPass !== false || !(world.dataflow._producersWithAHeldWireList instanceof Set)) throw new Error('the engine holds no wire list for a walk\'s end');
      var ensure = E.ensureWireEdges;
      E.ensureWireEdges = function () { if (this._walkingAPass) return; return ensure.apply(this, arguments); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
