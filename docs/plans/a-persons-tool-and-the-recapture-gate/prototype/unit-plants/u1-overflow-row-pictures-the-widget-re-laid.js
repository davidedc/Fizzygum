// THE UNIT PLANT u1-overflow-row-pictures-the-widget-re-laid (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["OverflowChevronButtonWdgt","TransformFrameWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-overflow-row-pictures-the-widget-re-laid: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var m = OverflowChevronButtonWdgt.prototype._miniatureOf; OverflowChevronButtonWdgt.prototype._miniatureOf = function (tool) { return m.call(this, tool instanceof TransformFrameWdgt ? tool.soleContent() : tool); };
      console.log('UNIT_PLANT installed u1-overflow-row-pictures-the-widget-re-laid');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-overflow-row-pictures-the-widget-re-laid ' + (e && e.stack || e)); }
  }, 5);
})();
