// PLANT (keys-to-the-focus plan, U3): a nudge moves the widget itself, not the figure that shows it
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    PanelWdgt.prototype.nudgeAsAStep = function (aWdgt, delta) { var placeBefore = this.placeOf(aWdgt); aWdgt.moveTo(aWdgt.position().add(delta)); this.noteWidgetPlacedOnMe(aWdgt, placeBefore, true); };
    console.log("PLANT_APPLIED passes-u3-a-turned-widget-moved-itself-not-its-figure");
  }, 1);
})();
