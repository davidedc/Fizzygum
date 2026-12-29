// PLANT (unit 2, the menu half of the command catalog): menu-choice-row-does-nothing
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-choice-row-does-nothing'); }
      return;
    }
    clearInterval(t);
    CommandCatalog.chooseFromMenu = function () {};
    console.log('PLANT menu-choice-row-does-nothing installed');
  }, 5);
})();
