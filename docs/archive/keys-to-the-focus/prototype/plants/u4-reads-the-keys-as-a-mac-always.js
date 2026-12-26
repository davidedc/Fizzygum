// PLANT (keys-to-the-focus plan, U4): a standing selection's keys are read by a Mac's chords whatever the person's keyboard family
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    var o = CaretWdgt.verbFor;
    var inSelectionKeys = false;
    var m = StringWdgt.prototype._moveExtendingMyStandingSelection;
    StringWdgt.prototype._moveExtendingMyStandingSelection = function () { inSelectionKeys = true; try { return m.apply(this, arguments); } finally { inSelectionKeys = false; } };
    CaretWdgt.verbFor = function (key, code, ctrlKey, altKey, metaKey, family) { return o.call(this, key, code, ctrlKey, altKey, metaKey, inSelectionKeys ? "mac" : family); };
    console.log("PLANT_APPLIED u4-reads-the-keys-as-a-mac-always");
  }, 1);
})();
