#!/usr/bin/env node
// make-plants.js -- writes one plant per rule of the declared tooltip, beside this file (plant-<rule>.js).
// A plant is a page script for the runners' --prelude= rail: it takes ONE rule out of a build that carries the
// plan's edits, so the new test (SystemTest_macroATooltipComesOfARest) can be seen failing on that rule's own
// claim. `faithful` takes nothing out: it swaps the hand's declaration for this file's re-statement of it, and
// the test must PASS on it, or the other plants' failures prove nothing about the rule each removes.
//   node make-plants.js            writes every plant
// On a build without the declared tooltip (today's) every plant says PLANT_NOT_APPLIED, which fails the run.
const fs = require('fs'), path = require('path');

// the hand's _declareToolTip, restated with one switch per rule (ActivePointerWdgt._declareToolTip is the original)
const DECLARE = `
    function declareWith(opts) {
      H._declareToolTip = function (atDrainedEvent) {
        var host = this._toolTipHostInReach();
        var now = opts.clock ? opts.clock.call(this, atDrainedEvent) : this._holdDecisionTime(atDrainedEvent);
        var place = this.position();
        var old = this._toolTipStay;
        if (host !== (old && old.host)) {
          if (!host) this._toolTipStay = undefined;
          else {
            this._toolTipStay = {host: host, restingAt: place, restingSince: now, rested: false, spent: false};
            if (opts.newHostKeepsTheWait && old) { this._toolTipStay.restingSince = old.restingSince; this._toolTipStay.rested = old.rested; }
            if (opts.newHostKeepsTheSpend && old) this._toolTipStay.spent = old.spent;
          }
        } else if (old && !place.equals(old.restingAt) && !opts.waitFromArrival) {
          old.restingAt = place;
          old.restingSince = now;
        }
        var stay = this._toolTipStay;
        var held = !opts.ignoreAHeldButton && this.mouseButton != null;
        var carrying = !opts.ignoreACarry && this.isThisPointerFloatDraggingSomething();
        var free = !held && !carrying;
        var stoodLongEnough = !!stay && (opts.noDelay || now - stay.restingSince >= WorldWdgt.preferencesAndSettings.toolTipDelayMs);
        if (stay && free && stoodLongEnough) stay.rested = true;
        var earned = !!stay && free && !stay.spent && (opts.tipGoesAtAMove ? stoodLongEnough : stay.rested);
        world.toolTipDeclared = earned ? {host: stay.host, contents: stay.host.toolTipMessage} : undefined;
      };
    }
    // a spend made from inside one of the hand's own handlers is dropped (the handler's other work is kept)
    function noSpendInside(handlerName) {
      var realHandler = H[handlerName], realSpend = H.spendToolTipStay, inside = false;
      H[handlerName] = function () { inside = true; try { return realHandler.apply(this, arguments); } finally { inside = false; } };
      H.spendToolTipStay = function () { if (inside) return; return realSpend.apply(this, arguments); };
    }`;

const RULES = {
  'faithful': ['nothing removed: the declaration restated (the control, which must PASS)',
    `declareWith({});`],
  'no-delay': ['a tip is declared the moment the pointer is over its widget',
    `declareWith({noDelay: true});`],
  'wait-from-arrival': ['the wait runs from the pointer coming onto the widget: its moves within it do not restart it',
    `declareWith({waitFromArrival: true});`],
  'tip-goes-at-a-move': ['a stay that has rested loses its tip at the pointer\'s next move within the widget',
    `declareWith({tipGoesAtAMove: true});`],
  'time-alone-decides': ['while a test plays, the per-cycle check reads the clock too, as it does off the harness',
    `declareWith({clock: function (atDrainedEvent) {
        var eventTime = WorldWdgt.timeOfEventBeingProcessed;
        if (atDrainedEvent) return eventTime;
        var cycleTime = world.inputClockNow();
        if (cycleTime == null || eventTime == null) return eventTime;
        var queued = world.inputEventsQueue[0];
        if (queued) cycleTime = Math.min(cycleTime, queued.time);
        return Math.max(eventTime, cycleTime);
      }});`],
  'new-host-keeps-the-wait': ['a pointer walking straight from one carrier onto another keeps the time it had stayed',
    `declareWith({newHostKeepsTheWait: true});`],
  'new-host-keeps-the-spend': ['a pointer walking straight from one carrier onto another keeps a stay it had spent, spent',
    `declareWith({newHostKeepsTheSpend: true});`],
  'held-button-does-not-suppress': ['a tip is declared while a button is held',
    `declareWith({ignoreAHeldButton: true});`],
  'carry-does-not-suppress': ['a tip is declared while the hand carries',
    `declareWith({ignoreACarry: true});`],
  'press-does-not-spend': ['a press leaves the stay unspent (a release still spends it)',
    `noSpendInside('processPointerDown');`],
  'release-does-not-spend': ['a release leaves the stay unspent (a press still spends it)',
    `noSpendInside('processPointerUp');`],
  'declared-at-events-only': ['the per-cycle re-sync declares nothing: only a drained move does',
    `var realDeclare = H._declareToolTip;
    H._declareToolTip = function (atDrainedEvent) { if (!atDrainedEvent) return; return realDeclare.apply(this, arguments); };`],
  'stale-tip-kept': ['the reconciler leaves the tip standing when nothing is declared',
    `var realReconcile = W.reconcileToolTip;
    W.reconcileToolTip = function () { if (!this.toolTipDeclared) return; return realReconcile.apply(this, arguments); };`],
  'words-read-once': ['a tip of the declared widget is kept whatever its words',
    `T.showsWhatIsDeclared = function (declared) { return this.widgetInvokingThis === declared.host; };`],
  'tip-does-not-follow': ['the tip is stood by its widget once, as it opens, and never again',
    `var realStand = T.standByMyRaiser;
    T.standByMyRaiser = function () { if (this.__plantStoodOnce) return; this.__plantStoodOnce = true; return realStand.apply(this, arguments); };`],
  'tip-not-an-overlay': ['the tip is an ordinary child of the world, not its overlay',
    `var realReconcile = W.reconcileToolTip;
    W.reconcileToolTip = function () { var r = realReconcile.apply(this, arguments); if (this.toolTipWdgt) this.toolTipWdgt._ephemeralOverlay = false; return r; };`],
  'tip-words-take-the-pointer': ['the words inside a tip are pointer targets',
    `delete T._showsChildAsAPicture;`],
};

for (const [rule, [title, body]] of Object.entries(RULES)) {
  const text = `// PLANT, generated by make-plants.js (edit that, not this): ${title}.
;(function () {
  var RULE = ${JSON.stringify(rule)};
  var looksSinceTheWorld = 0;
  var timer = setInterval(function () {
    if (typeof ActivePointerWdgt === 'undefined' || typeof WorldWdgt === 'undefined' || typeof ToolTipWdgt === 'undefined') return;
    var H = ActivePointerWdgt.prototype, W = WorldWdgt.prototype, T = ToolTipWdgt.prototype;
    var hooksPresent = typeof H._declareToolTip === 'function' && typeof H.spendToolTipStay === 'function' &&
      typeof W.reconcileToolTip === 'function' && typeof T.standByMyRaiser === 'function' &&
      typeof T.showsWhatIsDeclared === 'function' && typeof T._showsChildAsAPicture === 'function';
    if (!hooksPresent) {
      if (typeof world !== 'undefined' && world instanceof WorldWdgt && ++looksSinceTheWorld > 60) {
        clearInterval(timer);
        console.error('PLANT_NOT_APPLIED: ' + RULE + ' -- this build has no declared tooltip to take a rule out of');
      }
      return;
    }
    clearInterval(timer);
${DECLARE}
    ${body}
    console.log('TOOLTIP_PLANT installed: ' + RULE);
  }, 5);
})();
`;
  fs.writeFileSync(path.join(__dirname, `plant-${rule}.js`), text);
}
console.log(`wrote ${Object.keys(RULES).length} plants beside ${path.basename(__filename)}`);
