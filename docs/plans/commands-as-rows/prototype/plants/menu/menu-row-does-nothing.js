// PLANT (unit 2, the menu half of the command catalog): menu-row-does-nothing
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-row-does-nothing'); }
      return;
    }
    clearInterval(t);
    CommandCatalog.performFromMenu = function () {};
    console.log('PLANT menu-row-does-nothing installed');
  }, 5);
})();
