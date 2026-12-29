// PLANT: code-off-value-is-times -- one fact of one row of a command table, changed
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CoreCommands === 'undefined' || typeof AuthoringCommands === 'undefined' || typeof CommandButtonWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED code-off-value-is-times'); }
      return;
    }
    clearInterval(t);
    var table = CoreCommands, original = table.rows;
    table.rows = function () { var rows = original.apply(this, arguments); rows["format as code"].flag.offValue = "timesFontStack"; return rows; };
    console.log('PLANT code-off-value-is-times installed');
  }, 5);
})();
