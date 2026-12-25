// THE PLANT OF THE FIX'S ABSENCE, for the PLANNED tree: a drag begun away from the pointer maps its point a second
// time, as the product did before the control-drag plan's U1 (the button's handler mapped a point the slider had
// already been handed in its own plane). The new track-press test must fail on it, on the turned and the nested
// bar and not on the upright one.
;(function () {
  var t = setInterval(function () {
    if (typeof ActivePointerWdgt === 'undefined' || typeof ActivePointerWdgt.prototype.nonFloatDragWdgtFarAwayToHere !== 'function') return;
    clearInterval(t);
    var real = ActivePointerWdgt.prototype.nonFloatDragWdgtFarAwayToHere;
    ActivePointerWdgt.prototype.nonFloatDragWdgtFarAwayToHere = function (wdgtFarAway, point) {
      return real.call(this, wdgtFarAway, wdgtFarAway.screenPointToMyPlane(point));
    };
    console.log('DOUBLE_MAP_PLANT installed');
  }, 5);
})();
