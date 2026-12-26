// PLANT (keys-to-the-focus plan, U3): a nudge joins the run still open, whatever widget it is of
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = SurfaceHistory.prototype.recordPlaced;
    SurfaceHistory.prototype.recordPlaced = function (aWdgt, kept, inARun) { if (inARun && this.openRun) return this.openRun; return o.call(this, aWdgt, kept, inARun); };
    console.log("PLANT_APPLIED u3-a-run-joins-any-widget");
  }, 1);
})();
