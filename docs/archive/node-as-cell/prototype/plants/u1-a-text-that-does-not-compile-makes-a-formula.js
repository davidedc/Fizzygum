// A PLANT (node-as-cell plan, unit 1): a text that does not compile makes a formula all the same, one that answers nothing: no #SYNTAX error is made.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-text-that-does-not-compile-makes-a-formula.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Formula === 'undefined' || typeof FormulaError === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (typeof Formula._functionOf !== 'function') throw new Error('no Formula._functionOf');
      var functionOf = Formula._functionOf;
      Formula._functionOf = function (wrapperSource) {
        try { return functionOf.call(this, wrapperSource); } catch (e) { return function () {}; }
      };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
