// PLANT (unit 2, one row of a text's menu): the menu's row of "change font" opens nothing at a press
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-no-act--change-font'); }
      return;
    }
    clearInterval(t);
    var openChoiceFromMenu = CommandCatalog.openChoiceFromMenu; CommandCatalog.openChoiceFromMenu = function (a, b, commandName) { if (commandName === "change font") return; return openChoiceFromMenu.apply(this, arguments); };
    console.log('PLANT menu-no-act--change-font installed');
  }, 5);
})();
