// PLANT (keys-to-the-focus plan, U3): the keys act on the ringed widget, whatever it stands on
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    WorldWdgt.prototype._itemTakingKeys = function () { return this._widgetBeingEdited(); };
    console.log("PLANT_APPLIED u3-acts-where-no-step-is-kept");
  }, 1);
})();
