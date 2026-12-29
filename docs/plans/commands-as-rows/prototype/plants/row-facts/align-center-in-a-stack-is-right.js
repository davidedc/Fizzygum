// PLANT: align-center-in-a-stack-is-right -- one fact of one row of a command table, changed
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CoreCommands === 'undefined' || typeof AuthoringCommands === 'undefined' || typeof CommandButtonWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED align-center-in-a-stack-is-right'); }
      return;
    }
    clearInterval(t);
    var table = CoreCommands, original = table.rows;
    table.rows = function () { var rows = original.apply(this, arguments); rows["align center"].orInAStack = "RIGHT"; return rows; };
    console.log('PLANT align-center-in-a-stack-is-right installed');
  }, 5);
})();
