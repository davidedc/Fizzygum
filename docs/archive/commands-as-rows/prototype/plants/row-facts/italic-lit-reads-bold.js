// PLANT: italic-lit-reads-bold -- one fact of one row of a command table, changed
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CoreCommands === 'undefined' || typeof AuthoringCommands === 'undefined' || typeof CommandButtonWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED italic-lit-reads-bold'); }
      return;
    }
    clearInterval(t);
    var table = CoreCommands, original = table.rows;
    table.rows = function () { var rows = original.apply(this, arguments); rows["italic"].flag.field = "isBold"; return rows; };
    console.log('PLANT italic-lit-reads-bold installed');
  }, 5);
})();
