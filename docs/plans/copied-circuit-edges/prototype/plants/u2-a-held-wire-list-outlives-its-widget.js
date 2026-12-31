// A PLANT (copied-circuit-edges plan, unit 2): a widget that dies in a pass keeps the wire list the engine held for it, which is then declared for the corpse.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-held-wire-list-outlives-its-widget.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof DataflowEngine === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      var E = DataflowEngine.prototype;
      if (typeof E._declareHeldWireLists !== 'function' || typeof E.ensureWireEdges !== 'function' || typeof E.removeAllEdgesOf !== 'function' || world.dataflow._walkingAPass !== false || !(world.dataflow._producersWithAHeldWireList instanceof Set)) throw new Error('the engine holds no wire list for a walk\'s end');
      var remove = E.removeAllEdgesOf;
      E.removeAllEdgesOf = function (node) { var held = this._producersWithAHeldWireList.has(node); var answer = remove.apply(this, arguments); if (held) this._producersWithAHeldWireList.add(node); return answer; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
