// PLANT (keys-to-the-focus plan, U2): a pop-up still mid-gesture is kept as a step
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof FrameWdgt === "undefined" || typeof SurfaceHistory === "undefined") return;
    clearInterval(t);
    PanelWdgt.prototype.keepsStepsOf = function (aWdgt) { return this.takesMarks() && !this.keepsArrivalsAsPaint() && !(aWdgt.isTopLevelWindow && aWdgt.isTopLevelWindow()); };
    console.log("PLANT_APPLIED u2-transient-popup-is-a-step");
  }, 1);
})();
