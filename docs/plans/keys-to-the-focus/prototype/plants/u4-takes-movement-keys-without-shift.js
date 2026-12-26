// PLANT (keys-to-the-focus plan, U4): a standing selection takes a movement key with no Shift held too
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    var o = StringWdgt.prototype._moveExtendingMyStandingSelection;
    StringWdgt.prototype._moveExtendingMyStandingSelection = function (key, code, shiftKey, ctrlKey, altKey, metaKey) { return o.call(this, key, code, true, ctrlKey, altKey, metaKey); };
    console.log("PLANT_APPLIED u4-takes-movement-keys-without-shift");
  }, 1);
})();
