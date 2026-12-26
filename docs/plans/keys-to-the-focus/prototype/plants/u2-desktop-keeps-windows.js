// PLANT (keys-to-the-focus plan, U2): the desktop keeps steps of the windows standing on it
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof FrameWdgt === "undefined" || typeof SurfaceHistory === "undefined") return;
    clearInterval(t);
    PanelWdgt.prototype.keepsStepsOf = function (aWdgt) { return this.takesMarks() && !this.keepsArrivalsAsPaint() && !(aWdgt.isTransientPopUp && aWdgt.isTransientPopUp()); };
    console.log("PLANT_APPLIED u2-desktop-keeps-windows");
  }, 1);
})();
