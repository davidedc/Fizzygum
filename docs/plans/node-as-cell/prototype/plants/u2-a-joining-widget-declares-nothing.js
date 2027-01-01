// A PLANT (node-as-cell plan, unit 2): a widget that joins the world declares no edge: the question the add asks of each widget of a joining subtree answers nothing.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-joining-widget-declares-nothing.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Widget === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Widget.prototype._declareDataflowEdges !== 'function') throw new Error('no Widget.prototype._declareDataflowEdges');
      Widget.prototype._declareDataflowEdges = function () {};
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
