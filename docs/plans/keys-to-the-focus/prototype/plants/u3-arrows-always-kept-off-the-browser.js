// PLANT (keys-to-the-focus plan, U3): an arrow is always a command of the world
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = WorldWdgt.prototype.keyIsACommand;
    WorldWdgt.prototype.keyIsACommand = function (key) { if (WorldWdgt.arrowDirectionOf(key)) return true; return o.apply(this, arguments); };
    console.log("PLANT_APPLIED u3-arrows-always-kept-off-the-browser");
  }, 1);
})();
