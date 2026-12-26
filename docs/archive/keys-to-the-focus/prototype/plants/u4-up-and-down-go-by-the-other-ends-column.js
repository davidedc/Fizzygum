// PLANT (keys-to-the-focus plan, U4): an Up or a Down lands under the column of the end the drag began at, not the moving end's
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    StringWdgt.prototype.processKeyDown = function (key, code, shiftKey, ctrlKey, altKey, metaKey) {
      var verb = this._moveExtendingMyStandingSelection(key, code, shiftKey, ctrlKey, altKey, metaKey);
      if (verb == null) return false;
      this._setEndMark(CaretWdgt.slotAMoveLandsOn(verb, this, this.endMark, this.startMark));
      return true;
    };
    console.log("PLANT_APPLIED u4-up-and-down-go-by-the-other-ends-column");
  }, 1);
})();
