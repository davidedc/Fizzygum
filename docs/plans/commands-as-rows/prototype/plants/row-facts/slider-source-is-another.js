// PLANT: slider-source-is-another -- one fact of one row of a command table, changed
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CoreCommands === 'undefined' || typeof AuthoringCommands === 'undefined' || typeof CommandButtonWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED slider-source-is-another'); }
      return;
    }
    clearInterval(t);
    var table = AuthoringCommands, original = table.rows;
    table.rows = function () { var rows = original.apply(this, arguments); rows["slider in cell"].with = ["new SliderWdgt 1, 10, 5, 1"]; return rows; };
    console.log('PLANT slider-source-is-another installed');
  }, 5);
})();
