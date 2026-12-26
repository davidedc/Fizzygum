// CENSUS PLANT: does a pointer ever stand over TWO widgets that carry a toolTipMessage, one inside the other?
// It reads the over-list each dispatch is handed and says each distinct pair once per page, by a console error the
// runner fails the test on (so the failing tests are the tests where it happens). It changes nothing.
;(function () {
  var seen = {};
  var t = setInterval(function () {
    if (typeof ActivePointerWdgt === 'undefined' || typeof ActivePointerWdgt.prototype._dispatchEventsFollowingMouseMove !== 'function') return;
    clearInterval(t);
    var real = ActivePointerWdgt.prototype._dispatchEventsFollowingMouseMove;
    ActivePointerWdgt.prototype._dispatchEventsFollowingMouseMove = function (topWdgt, mouseOverNew) {
      var carriers = [];
      if (mouseOverNew && mouseOverNew.forEach) mouseOverNew.forEach(function (w) { if (w.toolTipMessage) carriers.push(w); });
      if (carriers.length > 1) {
        var key = carriers.map(function (w) { return w.constructor.name; }).join(' > ');
        if (!seen[key]) { seen[key] = true; console.error('TIP_NESTED_CARRIERS: ' + key + ' | ' + carriers.map(function (w) { return JSON.stringify(String(w.toolTipMessage).slice(0, 30)); }).join(' ; ')); }
      }
      return real.apply(this, arguments);
    };
    console.log('TOOLTIP_PLANT installed: nested-carriers census');
  }, 5);
})();
