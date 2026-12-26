// PLANT (keys-to-the-focus plan, U4): a text takes no key (today's behaviour): the selection a drag left is not extended
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    StringWdgt.prototype.processKeyDown = function () { return false; };
    console.log("PLANT_APPLIED u4-a-standing-selection-takes-no-key");
  }, 1);
})();
