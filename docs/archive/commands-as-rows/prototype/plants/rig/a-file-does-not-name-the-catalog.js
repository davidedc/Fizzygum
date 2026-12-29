// PLANT (unit 2, the serialization rig's world.pinnedTextMenu.commandRowsActAfterSnapshot): a file does not hold
// the command catalog by its class key, so a saved menu row's target and its tick's source are not the class a
// loaded world dispatches to.
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof WellKnownObjects === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED a-file-does-not-name-the-catalog'); }
      return;
    }
    clearInterval(t);
    var real = WellKnownObjects.classKeyFor;
    WellKnownObjects.classKeyFor = function (value) { return value === CommandCatalog ? undefined : real.call(this, value); };
    console.log('PLANT a-file-does-not-name-the-catalog installed');
  }, 5);
})();
