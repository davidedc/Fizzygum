// PLANT (unit 2, the menu half of the command catalog): menu-row-drops-its-enablement
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-row-drops-its-enablement'); }
      return;
    }
    clearInterval(t);
    var addRowTo = CommandCatalog.addRowTo; CommandCatalog.addRowTo = function (menu, commandName, subject, opts) { var kept = Object.assign({}, opts || {}); delete kept.enablement; return addRowTo.call(this, menu, commandName, subject, kept); };
    console.log('PLANT menu-row-drops-its-enablement installed');
  }, 5);
})();
