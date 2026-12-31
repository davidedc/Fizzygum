// A PLANT (wires-for-any-value-widget plan, unit 2): a switch's menu does not end with its wiring's rows.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-a-switchs-menu-gains-no-connection-rows.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || typeof SwitchButtonWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!Object.prototype.hasOwnProperty.call(SwitchButtonWdgt.prototype, 'addWidgetSpecificMenuEntries')) throw new Error('a switch has no menu rows of its own');
      SwitchButtonWdgt.prototype.addWidgetSpecificMenuEntries = function (opener, menu) { return Widget.prototype.addWidgetSpecificMenuEntries.call(this, opener, menu); };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
