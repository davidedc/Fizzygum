// PLANT (keys-to-the-focus plan, U4): the one landing table sends a Mac's word jump right to the next word's start
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    var o = CaretWdgt.slotAMoveLandsOn;
    CaretWdgt.slotAMoveLandsOn = function (verb, text, slot, columnSlot) { return o.call(this, verb === "goWordEnd" ? "goNextWordStart" : verb, text, slot, columnSlot); };
    console.log("PLANT_APPLIED u4-a-word-right-lands-on-the-next-words-start");
  }, 1);
})();
