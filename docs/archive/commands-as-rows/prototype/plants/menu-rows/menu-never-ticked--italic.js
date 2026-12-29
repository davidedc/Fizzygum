// PLANT (unit 2, one row of a text's menu): the menu's row of "italic" is built with no tick
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-never-ticked--italic'); }
      return;
    }
    clearInterval(t);
    var addRowTo = CommandCatalog.addRowTo, showsAState = CommandCatalog.showsAState; CommandCatalog.addRowTo = function (menu, commandName) { if (commandName !== "italic") return addRowTo.apply(this, arguments); CommandCatalog.showsAState = function () { return false; }; try { return addRowTo.apply(this, arguments); } finally { CommandCatalog.showsAState = showsAState; } };
    console.log('PLANT menu-never-ticked--italic installed');
  }, 5);
})();
