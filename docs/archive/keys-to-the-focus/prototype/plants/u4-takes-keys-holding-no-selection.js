// PLANT (keys-to-the-focus plan, U4): a text the hand still names takes the keys though it holds no selection any more
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    StringWdgt.prototype._moveExtendingMyStandingSelection = function (key, code, shiftKey, ctrlKey, altKey, metaKey) {
      if (!(shiftKey && world.textHoldingSelection() === this)) return undefined;
      var verb = CaretWdgt.verbFor(key, code, ctrlKey, altKey, metaKey, world.user.keyboardFamily);
      return (CaretWdgt.slotAMoveLandsOn(verb, this, this.endMark, this.endMark) != null) ? verb : undefined;
    };
    console.log("PLANT_APPLIED u4-takes-keys-holding-no-selection");
  }, 1);
})();
