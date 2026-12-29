// A PLANT of the one-order-of-undo plan: a text that goes when left empty keeps the typing of its first edit (the absence of the note rule)
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['StringWdgt'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    StringWdgt.prototype.undoLeadsBackToNoLetters = function () { return false; };
    console.log('PLANT installed: u2-a-notes-first-typing-is-kept.js');
  }, 2);
})();
