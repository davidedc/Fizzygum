// THE UNIT PLANT u1-art-row-at-another-size (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["AuthoringProducts","Point","PanelWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-art-row-at-another-size: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var r = AuthoringProducts.rows; AuthoringProducts.rows = function () { var rows = r.call(this); rows["heart"] = Object.assign({}, rows["heart"], { extent: new Point(90, 90) }); return rows; };
      console.log('UNIT_PLANT installed u1-art-row-at-another-size');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-art-row-at-another-size ' + (e && e.stack || e)); }
  }, 5);
})();
