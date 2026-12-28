// THE UNIT PLANT u1-a-turned-widget-is-cut (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["TransformFrameWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-a-turned-widget-is-cut: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      TransformFrameWdgt.prototype._slotRound = function (c) { var b = c.bounds; return new Rectangle(b.left(), b.top(), b.right(), b.bottom()); };
      console.log('UNIT_PLANT installed u1-a-turned-widget-is-cut');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-a-turned-widget-is-cut ' + (e && e.stack || e)); }
  }, 5);
})();
