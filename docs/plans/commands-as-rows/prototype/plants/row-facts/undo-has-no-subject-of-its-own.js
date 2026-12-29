// PLANT: undo-has-no-subject-of-its-own -- one fact of one row of a command table, changed
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CoreCommands === 'undefined' || typeof AuthoringCommands === 'undefined' || typeof CommandButtonWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED undo-has-no-subject-of-its-own'); }
      return;
    }
    clearInterval(t);
    var table = CoreCommands, original = table.rows;
    table.rows = function () { var rows = original.apply(this, arguments); delete rows["undo"].subject; return rows; };
    console.log('PLANT undo-has-no-subject-of-its-own installed');
  }, 5);
})();
