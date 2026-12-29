// INSTRUMENT (no fault): which test reaches which row of the command tables, and how. Wraps the command
// catalog's statics and prints one line per (test, reach) pair, once:
//     COMMAND_REACH|<test>|<what>|<command>
// <what>: perform, choose, on (its state read ON), off (read OFF), asked (it can be asked of a subject),
// refused (it cannot be asked of the subject it was handed), cell (a cell of it was made); and from unit 2 on
// menu-row (a menu was built with a row of it), menu-perform, menu-open-choice, menu-choose.
// Rides the plant rail under the suite runner's --verbose. Prints "PLANT reach-instrument installed" once applied.
;(function () {
  var polls = 0, said = new Set(), t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof CommandButtonWdgt === 'undefined' || typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED reach-instrument'); }
      return;
    }
    clearInterval(t);
    var testNow = function () { var a = window.world && world.automator; return (a && a.player && a.player.nameOfTestBeingPlayed) || '(no test)'; };
    var say = function (what, command) {
      var line = 'COMMAND_REACH|' + testNow() + '|' + what + '|' + command;
      if (!said.has(line)) { said.add(line); console.log(line); }
    };
    var wrap = function (name, note) {
      var original = CommandCatalog[name];
      CommandCatalog[name] = function () { var answer = original.apply(this, arguments); note(arguments, answer); return answer; };
    };
    wrap('perform', function (args) { say('perform', args[0]); });
    wrap('choose', function (args) { say('choose', args[0]); });
    wrap('isOnFor', function (args, answer) { if (CommandCatalog.showsAState(args[0])) say(answer ? 'on' : 'off', args[0]); });
    wrap('canBeAskedOf', function (args, answer) { if (args[1] != null) say(answer ? 'asked' : 'refused', args[0]); });
    // the menu half (unit 2 on): a row of a command built into a menu, pressed, its choice opened, a value chosen
    if (CommandCatalog.addRowTo) {
      wrap('addRowTo', function (args) { say('menu-row', args[1]); });
      wrap('performFromMenu', function (args) { say('menu-perform', args[2]); });
      wrap('openChoiceFromMenu', function (args) { say('menu-open-choice', args[2]); });
      wrap('chooseFromMenu', function (args) { say('menu-choose', args[3]); });
    }
    var createAppearance = CommandButtonWdgt.prototype.createAppearance;
    CommandButtonWdgt.prototype.createAppearance = function () { say('cell', this.commandName); return createAppearance.apply(this, arguments); };
    console.log('PLANT reach-instrument installed');
  }, 5);
})();
