// THE UNIT PLANT u1-art-has-no-hover-words (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["ToolPanelWdgt","CreatorButtonWdgt","PanelWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-art-has-no-hover-words: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { if (lid instanceof CreatorButtonWdgt) lid.toolTipMessage = undefined; return c.apply(this, arguments); };
      console.log('UNIT_PLANT installed u1-art-has-no-hover-words');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-art-has-no-hover-words ' + (e && e.stack || e)); }
  }, 5);
})();
