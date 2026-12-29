// PLANT (unit 2, the menu half of the command catalog): menu-ticks-are-announced-by-no-one
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED menu-ticks-are-announced-by-no-one'); }
      return;
    }
    clearInterval(t);
    var tickWhen = MenuRowReflectionSpec.tickWhen; MenuRowReflectionSpec.tickWhen = function (source, readerName, value, label, opts) { if (source === CommandCatalog) { opts = Object.assign({}, opts); delete opts.announcedBy; } return tickWhen.call(this, source, readerName, value, label, opts); };
    console.log('PLANT menu-ticks-are-announced-by-no-one installed');
  }, 5);
})();
