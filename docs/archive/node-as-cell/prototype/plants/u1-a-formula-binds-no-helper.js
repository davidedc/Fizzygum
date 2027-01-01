// A PLANT (node-as-cell plan, unit 1): a formula binds no helper name: mix is an unknown name in it.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-formula-binds-no-helper.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Formula === 'undefined' || typeof FormulaHelpers === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof FormulaHelpers.mix !== 'function') throw new Error('no FormulaHelpers.mix');
      delete FormulaHelpers.mix;
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
