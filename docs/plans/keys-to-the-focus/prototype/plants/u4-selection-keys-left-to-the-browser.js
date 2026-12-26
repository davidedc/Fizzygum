// PLANT (keys-to-the-focus plan, U4): the keys a standing selection takes are not said to be commands: the browser's default stays on them
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof StringWdgt === "undefined" || typeof CaretWdgt === "undefined" || typeof TextWdgt === "undefined") return;
    clearInterval(t);
    StringWdgt.prototype.actsOnKeyAsCommand = function () { return false; };
    console.log("PLANT_APPLIED u4-selection-keys-left-to-the-browser");
  }, 1);
})();
