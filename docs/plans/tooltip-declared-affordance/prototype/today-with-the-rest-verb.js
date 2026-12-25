// today-with-the-rest-verb.js -- a page script for the runners' --prelude= rail, for a build WITHOUT the plan's
// edits (today's). It gives today's build the two things the new test reads and today's build lacks: the macro
// toolkit's verb restPointer_InputEvents, written as the plan writes it, and the preference the verb and the test
// read for the tip's delay, toolTipDelayMs, at today's 500 ms (the default ToolTipWdgt's countdown has). It changes
// nothing else: today's tooltip is untouched. So SystemTest_macroATooltipComesOfARest can PLAY on today's tooltip,
// and the claims it fails there are what the plan changes for a person. On a build that has the verb it installs
// nothing and says so.
(function () {
  var tries = 0;
  (function install() {
    var ready = typeof MacroToolkit !== 'undefined' && typeof PointermoveInputEvent !== 'undefined' && typeof WorldWdgt !== 'undefined' && typeof PreferencesAndSettings !== 'undefined';
    if (!ready) { if (++tries > 4000) return console.error('PLANT_NOT_APPLIED: today-with-the-rest-verb -- no MacroToolkit in this page'); return setTimeout(install, 5); }
    if (MacroToolkit.prototype.restPointer_InputEvents) return console.log('TOOLTIP_PLANT not needed: this build has restPointer_InputEvents');
    PreferencesAndSettings.prototype.toolTipDelayMs = 500;
    MacroToolkit.prototype.restPointer_InputEvents = function (startTime) {
      if (startTime === undefined) startTime = this.stepTimeNow();
      var hand = world.hand;
      if (this.fingerMode() && !(hand.mouseButton != null || hand.isThisPointerFloatDraggingSomething())) return;
      if (world.inputEventsQueue.length > 0) throw new Error('restPointer_InputEvents: events are still queued');
      var place = hand.position();
      var restedAbs = this.scaledAbs(startTime) + WorldWdgt.preferencesAndSettings.toolTipDelayMs + MacroToolkit.holdWindowMarginMs;
      if (this.fingerMode()) {
        if (hand.mouseButton != null) this._queueTouchMove(place, restedAbs); else this._queueTouchCarryMove(place, restedAbs);
      } else {
        var buttons = hand.mouseButton === 'right' ? 2 : hand.mouseButton != null ? 1 : 0;
        this._queueInputEvent(PointermoveInputEvent.synthetic(0, buttons, false, false, false, false, restedAbs, place.x, place.y), true);
      }
      return restedAbs;
    };
    console.log('TOOLTIP_PLANT installed: today-with-the-rest-verb');
  })();
})();
