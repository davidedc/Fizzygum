// OBSERVER (keys-to-the-focus plan, U4): which movement verbs land through CaretWdgt.slotAMoveLandsOn, asked by whom
// (a caret's move, a delete chord, a standing selection's key), in which test. One line per (asker, verb, test).
;(function () {
  var t = setInterval(function () {
    if (typeof CaretWdgt === "undefined" || typeof StringWdgt === "undefined") return;
    clearInterval(t);
    var seen = {};
    var who = "caret-move";
    ["deleteToWordStart", "deleteToLineStart", "deleteToWordEnd", "deleteToNextWordStart"].forEach(function (n) {
      var o = CaretWdgt.prototype[n];
      CaretWdgt.prototype[n] = function () { var w = who; who = "delete-chord"; try { return o.apply(this, arguments); } finally { who = w; } };
    });
    ["processKeyDown", "actsOnKeyAsCommand"].forEach(function (n) {
      var o = StringWdgt.prototype[n];
      StringWdgt.prototype[n] = function () { var w = who; who = "selection-key"; try { return o.apply(this, arguments); } finally { who = w; } };
    });
    var o = CaretWdgt.slotAMoveLandsOn;
    CaretWdgt.slotAMoveLandsOn = function (verb) {
      var player = (typeof world !== "undefined" && world && world.automator) ? world.automator.player : undefined;
      var test = (player && player.nameOfTestBeingPlayed) || "?";
      var k = who + " " + verb + " " + test;
      if (!seen[k]) { seen[k] = 1; console.log("U4_LANDING " + k); }
      return o.apply(this, arguments);
    };
    console.log("PLANT_APPLIED census-u4-landings");
  }, 1);
})();
