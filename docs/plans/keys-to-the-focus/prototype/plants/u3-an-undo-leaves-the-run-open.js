// PLANT (keys-to-the-focus plan, U3): an undo does not close the run still open
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = SurfaceHistory.prototype.takeForUndo;
    SurfaceHistory.prototype.takeForUndo = function () { var run = this.openRun; var step = o.apply(this, arguments); this.openRun = run; return step; };
    console.log("PLANT_APPLIED u3-an-undo-leaves-the-run-open");
  }, 1);
})();
