// plant-log-tips.js -- an INSTRUMENT for the runners' --prelude= rail, on a build that carries the declared tooltip:
// it says, for every tooltip the world's reconciler makes, whose it is, its words, the time of the event being
// processed and the time the pointer came to stand where it stands (TIP_MADE ...), and when a tip goes (TIP_GONE).
// It changes nothing. Used to find why a test shows a tip at one playback speed and none at another:
//   node scripts/run-macro-test-headless.js SystemTest_<name> --speed=normal --prelude=/abs/plant-log-tips.js
;(function () {
  var timer = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || typeof WorldWdgt.prototype.reconcileToolTip !== 'function') return;
    clearInterval(timer);
    var real = WorldWdgt.prototype.reconcileToolTip;
    WorldWdgt.prototype.reconcileToolTip = function () {
      var had = this.toolTipWdgt;
      var r = real.apply(this, arguments);
      if (this.toolTipWdgt && this.toolTipWdgt !== had) {
        var h = this.toolTipDeclared.host, stay = this.hand._toolTipStay;
        console.log('TIP_MADE host=' + h.constructor.name + ' words=' + JSON.stringify(String(h.toolTipMessage).slice(0, 40)) +
          ' at=' + Math.round(WorldWdgt.timeOfEventBeingProcessed) + ' restingSince=' + Math.round(stay && stay.restingSince) + ' hand=' + this.hand.position().toString());
      }
      if (had && !this.toolTipWdgt) console.log('TIP_GONE at=' + Math.round(WorldWdgt.timeOfEventBeingProcessed) + ' hand=' + this.hand.position().toString());
      return r;
    };
    console.log('TOOLTIP_PLANT installed: log-tips');
  }, 5);
})();
