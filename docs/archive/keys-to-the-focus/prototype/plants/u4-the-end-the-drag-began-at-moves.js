// PLANT (keys-to-the-focus plan, U4): the keys keep the two marks in order, so the selection cannot cross the end the drag began at
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    StringWdgt.prototype.processKeyDown = function (key, code, shiftKey, ctrlKey, altKey, metaKey) {
      var verb = this._moveExtendingMyStandingSelection(key, code, shiftKey, ctrlKey, altKey, metaKey);
      if (verb == null) return false;
      this.selectBetween(this.startMark, CaretWdgt.slotAMoveLandsOn(verb, this, this.endMark, this.endMark));
      return true;
    };
    console.log("PLANT_APPLIED u4-the-end-the-drag-began-at-moves");
  }, 1);
})();
