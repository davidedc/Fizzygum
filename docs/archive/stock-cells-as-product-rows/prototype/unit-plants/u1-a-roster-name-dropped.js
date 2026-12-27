// THE UNIT PLANT u1-a-roster-name-dropped (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["ToolbarWdgt","PanelWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-a-roster-name-dropped: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var c = ToolbarWdgt.prototype._creatorsOf; ToolbarWdgt.prototype._creatorsOf = function (names) { return c.call(this, names.filter(function (n) { return n !== "heart"; })); };
      console.log('UNIT_PLANT installed u1-a-roster-name-dropped');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-a-roster-name-dropped ' + (e && e.stack || e)); }
  }, 5);
})();
