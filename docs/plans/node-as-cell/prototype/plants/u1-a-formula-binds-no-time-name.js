// A PLANT (node-as-cell plan, unit 1): seconds and frame are no names of a formula: the table of time names is empty.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-formula-binds-no-time-name.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Formula === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!Formula.TIME_SOURCES || typeof Formula.TIME_SOURCES.frame !== 'function') throw new Error('no Formula.TIME_SOURCES.frame');
      Formula.TIME_SOURCES = {};
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
