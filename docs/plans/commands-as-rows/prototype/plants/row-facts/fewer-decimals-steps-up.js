// PLANT: fewer-decimals-steps-up -- one fact of one row of a command table, changed
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CoreCommands === 'undefined' || typeof AuthoringCommands === 'undefined' || typeof CommandButtonWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED fewer-decimals-steps-up'); }
      return;
    }
    clearInterval(t);
    var table = AuthoringCommands, original = table.rows;
    table.rows = function () { var rows = original.apply(this, arguments); rows["fewer decimals"].steps.by = function (n) { return n + 1; }; return rows; };
    console.log('PLANT fewer-decimals-steps-up installed');
  }, 5);
})();
