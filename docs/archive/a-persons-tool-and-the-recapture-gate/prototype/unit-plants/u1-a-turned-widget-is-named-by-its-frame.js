// THE UNIT PLANT u1-a-turned-widget-is-named-by-its-frame (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["ToolPanelWdgt","TransformFrameWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-a-turned-widget-is-named-by-its-frame: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { if (tool instanceof TransformFrameWdgt) tool.soleContent = function () { return undefined; }; try { return c.apply(this, arguments); } finally { if (tool instanceof TransformFrameWdgt) delete tool.soleContent; } };
      console.log('UNIT_PLANT installed u1-a-turned-widget-is-named-by-its-frame');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-a-turned-widget-is-named-by-its-frame ' + (e && e.stack || e)); }
  }, 5);
})();
