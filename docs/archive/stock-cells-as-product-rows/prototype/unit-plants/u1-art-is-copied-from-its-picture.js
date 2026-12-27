// THE UNIT PLANT u1-art-is-copied-from-its-picture (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["CreatorButtonWdgt","GlassBoxBottomWdgt","PanelWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-art-is-copied-from-its-picture: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var m = CreatorButtonWdgt.prototype._createWidgetToBeHandled;
      CreatorButtonWdgt.prototype._createWidgetToBeHandled = function () { var cell = this.parent; if (!this._row().face && cell && cell.lid === this && cell.copyOfToolToHandOut) return cell.copyOfToolToHandOut(); return m.apply(this, arguments); };
      console.log('UNIT_PLANT installed u1-art-is-copied-from-its-picture');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-art-is-copied-from-its-picture ' + (e && e.stack || e)); }
  }, 5);
})();
