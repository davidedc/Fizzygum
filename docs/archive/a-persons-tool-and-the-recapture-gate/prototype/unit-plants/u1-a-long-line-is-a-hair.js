// THE UNIT PLANT u1-a-long-line-is-a-hair (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["TransformFrameWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-a-long-line-is-a-hair: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var s = TransformFrameWdgt.prototype._setScaleNoSettle, m = TransformFrameWdgt.prototype._showSmallInNoSettle;
      TransformFrameWdgt.prototype._showSmallInNoSettle = function (box) { var fit = Math.min(1, Math.min(box.width() / this.width(), box.height() / this.height())); this._setScaleNoSettle = function () { return s.call(this, fit); }; try { return m.call(this, box); } finally { delete this._setScaleNoSettle; } };
      console.log('UNIT_PLANT installed u1-a-long-line-is-a-hair');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-a-long-line-is-a-hair ' + (e && e.stack || e)); }
  }, 5);
})();
