// PLANT (unit 2, the menu half of the command catalog): menu-choice-rows-drop-their-enablement
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-choice-rows-drop-their-enablement'); }
      return;
    }
    clearInterval(t);
    var open = CommandCatalog.openChoiceFromMenu; CommandCatalog.openChoiceFromMenu = function (menuItem) { var kept = menuItem.rowEnablement; menuItem.rowEnablement = undefined; try { return open.apply(this, arguments); } finally { menuItem.rowEnablement = kept; } };
    console.log('PLANT menu-choice-rows-drop-their-enablement installed');
  }, 5);
})();
