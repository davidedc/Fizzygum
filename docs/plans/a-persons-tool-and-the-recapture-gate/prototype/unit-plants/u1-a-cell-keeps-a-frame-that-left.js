// THE UNIT PLANT u1-a-cell-keeps-a-frame-that-left (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["GlassBoxBottomWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-a-cell-keeps-a-frame-that-left: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var r = GlassBoxBottomWdgt.prototype._reactToChildRemoved; GlassBoxBottomWdgt.prototype._reactToChildRemoved = function (child) { var m = this.miniature; r.call(this, child); this.miniature = m; };
      console.log('UNIT_PLANT installed u1-a-cell-keeps-a-frame-that-left');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-a-cell-keeps-a-frame-that-left ' + (e && e.stack || e)); }
  }, 5);
})();
