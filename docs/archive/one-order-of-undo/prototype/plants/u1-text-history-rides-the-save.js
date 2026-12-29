// A PLANT of the one-order-of-undo plan: a text's history rides its save again (the absence of ruling 4's save half)
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['StringWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    StringWdgt.serializationTransients = [];
    console.log('PLANT installed: u1-text-history-rides-the-save.js');
  }, 2);
})();
