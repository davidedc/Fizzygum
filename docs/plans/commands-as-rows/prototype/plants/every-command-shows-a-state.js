// PLANT: every command's cell says its command shows a state, so a toolbar overflow row for a command that never
// lights (a font size, the snippets window) gets a tick of its own and its menu reserves a tick column. What the
// claim "an overflow row ticks only for a command that shows a state" must be seen failing by.
// Rides the plant rail: --prelude=<abs path>. Prints "PLANT every-command-shows-a-state installed" once applied.
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandButtonWdgt === 'undefined' || !CommandButtonWdgt.prototype.showsAState) {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED every-command-shows-a-state: CommandButtonWdgt.showsAState is not in the page'); }
      return;
    }
    clearInterval(t);
    CommandButtonWdgt.prototype.showsAState = function () { return true; };
    console.log('PLANT every-command-shows-a-state installed');
  }, 5);
})();
