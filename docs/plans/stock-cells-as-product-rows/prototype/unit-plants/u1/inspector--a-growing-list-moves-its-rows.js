// PLANT inspector--a-growing-list-moves-its-rows -- breaks the rule: a list that GROWS keeps its rows where it
// built them and keeps its offset. Puts back the vertical half of the ListWdgt extent apply the inspector arc
// deleted (its own plant, .scratch/inspector-browser-loop/u2/plants/BodyStandsBelowItsLists--a-growing-list-moves-its-rows.js,
// no longer applies: Widget._moveRightSideTo is gone).
// MUST FAIL: SystemTest_macroInspectorBodyStandsBelowItsLists on "A LIST THAT GROWS KEEPS ITS ROWS WHERE THEY WERE BUILT".
(function () {
  'use strict';
  var W = window;
  var NAME = 'PLANT inspector--a-growing-list-moves-its-rows';
  function theWorld() { var w = W.world; return typeof W.WorldWdgt === 'function' && w instanceof W.WorldWdgt ? w : undefined; }
  function install() {
    if (!(W.ListWdgt && W.ViewportWdgt && W.ViewportWdgt.prototype._applyExtent && W.Widget && W.Widget.prototype._applyMoveTo && W.Point)) return false;
    W.ListWdgt.prototype._applyExtent = function (aPoint) {
      if (!aPoint.equals(this.extent())) {
        var lb = this.listContents.boundingBox();
        var windowBottom = this.contents.top() + this.scrollOffsetY + aPoint.y;
        if (windowBottom > lb.bottom() && aPoint.y <= lb.height()) {
          this.listContents._applyMoveTo(new W.Point(this.listContents.left(), windowBottom - this.listContents.height()));
        }
        return W.ViewportWdgt.prototype._applyExtent.call(this, aPoint);
      }
    };
    console.log(NAME + ' installed');
    return true;
  }
  (function poll() {
    if (!theWorld()) { setTimeout(poll, 5); return; }
    if (!install()) console.error('PLANT_NOT_APPLIED ' + NAME);
  })();
})();
