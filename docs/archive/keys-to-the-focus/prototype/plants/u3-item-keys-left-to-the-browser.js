// PLANT (keys-to-the-focus plan, U3): a key the world acts on an item for is no command: the browser default stays on it
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = WorldWdgt.prototype.keyIsACommand;
    WorldWdgt.prototype.keyIsACommand = function () { if (!this.caret) { var v = this.focusVerbForKey.apply(this, arguments); if (v === "nudge" || v === "delete") return false; } return o.apply(this, arguments); };
    console.log("PLANT_APPLIED u3-item-keys-left-to-the-browser");
  }, 1);
})();
