// PLANT (keys-to-the-focus plan, U3): the arrows are no verb of the world (today's behaviour)
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = WorldWdgt.prototype.focusVerbForKey;
    WorldWdgt.prototype.focusVerbForKey = function () { var v = o.apply(this, arguments); return v === "nudge" ? undefined : v; };
    console.log("PLANT_APPLIED u3-no-nudge");
  }, 1);
})();
