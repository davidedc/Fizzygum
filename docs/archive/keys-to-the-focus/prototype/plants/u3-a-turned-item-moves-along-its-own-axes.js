// PLANT (keys-to-the-focus plan, U3): an arrow moves a turned item along the item's own turned axes, not the surface's
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = PanelWdgt.prototype.nudgeAsAStep;
    PanelWdgt.prototype.nudgeAsAStep = function (aWdgt, delta) {
      var a = aWdgt.rotationDegrees() * Math.PI / 180;
      return o.call(this, aWdgt, new Point(Math.round(delta.x * Math.cos(a) - delta.y * Math.sin(a)), Math.round(delta.x * Math.sin(a) + delta.y * Math.cos(a))));
    };
    console.log("PLANT_APPLIED u3-a-turned-item-moves-along-its-own-axes");
  }, 1);
})();
