// PLANT (keys-to-the-focus plan, U3): Delete and Backspace are no verb of the world (today's behaviour)
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = WorldWdgt.prototype.focusVerbForKey;
    WorldWdgt.prototype.focusVerbForKey = function () { var v = o.apply(this, arguments); return v === "delete" ? undefined : v; };
    console.log("PLANT_APPLIED u3-no-delete-key");
  }, 1);
})();
