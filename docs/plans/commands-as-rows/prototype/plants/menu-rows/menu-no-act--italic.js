// PLANT (unit 2, one row of a text's menu): the menu's row of "italic" does nothing at a press
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-no-act--italic'); }
      return;
    }
    clearInterval(t);
    var performFromMenu = CommandCatalog.performFromMenu; CommandCatalog.performFromMenu = function (a, b, commandName, subject) { if (commandName === "italic") return; return performFromMenu.apply(this, arguments); };
    console.log('PLANT menu-no-act--italic installed');
  }, 5);
})();
