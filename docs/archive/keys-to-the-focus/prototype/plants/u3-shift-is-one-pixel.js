// PLANT (keys-to-the-focus plan, U3): a nudge with Shift held reaches one pixel
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = PanelWdgt.prototype.nudgeAsAStep;
    PanelWdgt.prototype.nudgeAsAStep = function (aWdgt, delta) { return o.call(this, aWdgt, new Point(Math.sign(delta.x), Math.sign(delta.y))); };
    console.log("PLANT_APPLIED u3-shift-is-one-pixel");
  }, 1);
})();
