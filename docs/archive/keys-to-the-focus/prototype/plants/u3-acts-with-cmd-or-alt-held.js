// PLANT (keys-to-the-focus plan, U3): Ctrl, Alt and Meta do not keep an item verb off
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === "undefined" || typeof PanelWdgt === "undefined" || typeof Widget === "undefined" || typeof SurfaceHistory === "undefined" || typeof Point === "undefined") return;
    clearInterval(t);
    var o = WorldWdgt.prototype.focusVerbForKey;
    WorldWdgt.prototype.focusVerbForKey = function (key, code, shiftKey, ctrlKey, altKey, metaKey) { var v = o.apply(this, arguments); if (v === undefined && (ctrlKey || altKey || metaKey)) v = o.call(this, key, code, shiftKey, false, false, false); return v; };
    console.log("PLANT_APPLIED u3-acts-with-cmd-or-alt-held");
  }, 1);
})();
