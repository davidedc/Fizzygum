// THE UNIT PLANT u1-persons-tool-gets-no-lid (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["ToolPanelWdgt","PanelWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-persons-tool-gets-no-lid: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { if (lid) return c.apply(this, arguments); var was = Object.getOwnPropertyDescriptor(tool, 'actionableAsThumbnail'); tool.actionableAsThumbnail = true; try { return c.call(this, tool, lid); } finally { if (was) Object.defineProperty(tool, 'actionableAsThumbnail', was); else delete tool.actionableAsThumbnail; } };
      console.log('UNIT_PLANT installed u1-persons-tool-gets-no-lid');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-persons-tool-gets-no-lid ' + (e && e.stack || e)); }
  }, 5);
})();
