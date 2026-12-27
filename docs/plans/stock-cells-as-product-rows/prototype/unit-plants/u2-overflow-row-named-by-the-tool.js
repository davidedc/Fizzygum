// THE UNIT PLANT u2-overflow-row-named-by-the-tool (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["OverflowChevronButtonWdgt","CreatorButtonWdgt","PanelWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u2-overflow-row-named-by-the-tool: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var a = OverflowChevronButtonWdgt.prototype.actOnClick; OverflowChevronButtonWdgt.prototype.actOnClick = function () {
        var cells = (this.parent && this.parent.cellsBehindTheOverflowChevron ? this.parent.cellsBehindTheOverflowChevron() : []).filter(function (c) { return c.lid instanceof CreatorButtonWdgt; });
        var words = cells.map(function (c) { return c.lid.toolTipMessage; }); cells.forEach(function (c) { c.lid.toolTipMessage = undefined; });
        try { return a.apply(this, arguments); } finally { cells.forEach(function (c, i) { c.lid.toolTipMessage = words[i]; }); } };
      console.log('UNIT_PLANT installed u2-overflow-row-named-by-the-tool');
    } catch (e) { console.error('UNIT_PLANT_FAILED u2-overflow-row-named-by-the-tool ' + (e && e.stack || e)); }
  }, 5);
})();
