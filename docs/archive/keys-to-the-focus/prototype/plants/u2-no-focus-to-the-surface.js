// PLANT (keys-to-the-focus plan, U2): the surface that takes a widget off does not become the focus
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof FrameWdgt === "undefined" || typeof SurfaceHistory === "undefined") return;
    clearInterval(t);
    PanelWdgt.prototype._removeAsAStepNoSettle = function (aWdgt) { if (!this._surfaceHistory) this._surfaceHistory = new SurfaceHistory(); this._takeOffNoSettle(this._surfaceHistory.recordRemoved(aWdgt)); };
    console.log("PLANT_APPLIED u2-no-focus-to-the-surface");
  }, 1);
})();
