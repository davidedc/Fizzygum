// PLANT (keys-to-the-focus plan, U3): the keys act on the editor focus, ringed or not
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    WorldWdgt.prototype._itemTakingKeys = function () { var f = this.editorFocusWdgt; if (f && f !== this && SurfaceHistory.surfaceKeepingStepsOf(f)) return f; };
    console.log("PLANT_APPLIED u3-acts-on-the-focus-without-the-ring");
  }, 1);
})();
