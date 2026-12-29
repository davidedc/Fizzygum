// PLANT (unit 2, the menu half of the command catalog): menu-row-is-never-ticked
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-row-is-never-ticked'); }
      return;
    }
    clearInterval(t);
    var addRowTo = CommandCatalog.addRowTo, showsAState = CommandCatalog.showsAState; CommandCatalog.addRowTo = function () { CommandCatalog.showsAState = function () { return false; }; try { return addRowTo.apply(this, arguments); } finally { CommandCatalog.showsAState = showsAState; } };
    console.log('PLANT menu-row-is-never-ticked installed');
  }, 5);
})();
