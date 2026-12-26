// PLANT (keys-to-the-focus plan, U2): a person's close is a program's close, as before the unit: no step, the focus where it was
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof FrameWdgt === "undefined" || typeof SurfaceHistory === "undefined") return;
    clearInterval(t);
    Widget.prototype._closeAsAStepNoSettle = function () { this._closeNoSettle(); };
    console.log("PLANT_APPLIED u2-close-is-no-step");
  }, 1);
})();
