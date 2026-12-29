// PLANT: a-row-nobody-presses -- a seventeenth row in core's command table, which no test presses
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CoreCommands === 'undefined' || typeof AuthoringCommands === 'undefined' || typeof CommandButtonWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED a-row-nobody-presses'); }
      return;
    }
    clearInterval(t);
    var table = CoreCommands, original = table.rows;
    table.rows = function () { var rows = original.apply(this, arguments); rows["strike through"] = { flag: { field: "isStruckThrough", set: "setStruckThrough" } }; return rows; };
    console.log('PLANT a-row-nobody-presses installed');
  }, 5);
})();
