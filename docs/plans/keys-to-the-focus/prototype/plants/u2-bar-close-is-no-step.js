// PLANT (keys-to-the-focus plan, U2): a window bar close button ends in a program close
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof FrameWdgt === "undefined" || typeof SurfaceHistory === "undefined") return;
    clearInterval(t);
    Widget.prototype.closeFromContainerFrame = function (containerWindow) { containerWindow.close(); };
    console.log("PLANT_APPLIED u2-bar-close-is-no-step");
  }, 1);
})();
