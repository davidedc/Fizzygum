// PLANT (keys-to-the-focus plan, U2): a removed step is taken back and again as a made one is
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof FrameWdgt === "undefined" || typeof SurfaceHistory === "undefined") return;
    clearInterval(t);
    var orig = SurfaceHistory.prototype.recordRemoved; SurfaceHistory.prototype.recordRemoved = function (aWdgt) { var step = orig.call(this, aWdgt); step.kind = "made"; return step; };
    console.log("PLANT_APPLIED u2-removed-step-acts-as-made");
  }, 1);
})();
