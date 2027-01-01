// A PLANT (node-as-cell plan, unit 2): a node does not register with the text of its formula box, so no change of it reaches the node.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-node-is-not-told-of-its-boxs-text.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof CalculatingPatchNodeWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof CalculatingPatchNodeWdgt.prototype._buildAndConnectChildrenNoSettle !== 'function') throw new Error('no CalculatingPatchNodeWdgt.prototype._buildAndConnectChildrenNoSettle');
      var build = CalculatingPatchNodeWdgt.prototype._buildAndConnectChildrenNoSettle;
      CalculatingPatchNodeWdgt.prototype._buildAndConnectChildrenNoSettle = function () {
        var answer = build.apply(this, arguments);
        if (this.textWidget.widgetToBeNotifiedOfTextModificationChange !== this) throw new Error('the node did not register with its formula text');
        this.textWidget.widgetToBeNotifiedOfTextModificationChange = undefined;
        return answer;
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
