// PLANT (keys-to-the-focus plan, U2): a program close records a step, as a person close does
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof FrameWdgt === "undefined" || typeof SurfaceHistory === "undefined") return;
    clearInterval(t);
    Widget.prototype.close = function () { this.closeAsAStep(); };
    console.log("PLANT_APPLIED u2-program-close-is-a-step");
  }, 1);
})();
