// PLANT (unit 2, the menu half of the command catalog): menu-choice-value-is-never-ticked
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-choice-value-is-never-ticked'); }
      return;
    }
    clearInterval(t);
    CommandCatalog.chosenFor = function () { return undefined; };
    console.log('PLANT menu-choice-value-is-never-ticked installed');
  }, 5);
})();
