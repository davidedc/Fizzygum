// THE UNIT PLANT u1-art-cell-shows-no-picture (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ["CreatorButtonWdgt","PanelWdgt"];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED u1-art-cell-shows-no-picture: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      CreatorButtonWdgt.prototype.pictureForMyCell = function () { return undefined; };
      console.log('UNIT_PLANT installed u1-art-cell-shows-no-picture');
    } catch (e) { console.error('UNIT_PLANT_FAILED u1-art-cell-shows-no-picture ' + (e && e.stack || e)); }
  }, 5);
})();
