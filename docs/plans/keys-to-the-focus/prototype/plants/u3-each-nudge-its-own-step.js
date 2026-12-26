// PLANT (keys-to-the-focus plan, U3): a nudge never joins a run: each is a step
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = SurfaceHistory.prototype.recordPlaced;
    SurfaceHistory.prototype.recordPlaced = function (aWdgt, kept, inARun) { return o.call(this, aWdgt, kept, false); };
    console.log("PLANT_APPLIED u3-each-nudge-its-own-step");
  }, 1);
})();
