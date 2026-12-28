// THE UNIT PLANT u1-persons-widget-is-squeezed (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["GlassBoxBottomWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-persons-widget-is-squeezed: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      GlassBoxBottomWdgt.prototype.showSmall = function (tool) { return this.add(tool); };
      console.log('UNIT_PLANT installed u1-persons-widget-is-squeezed');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-persons-widget-is-squeezed ' + (e && e.stack || e)); }
  }, 5);
})();
