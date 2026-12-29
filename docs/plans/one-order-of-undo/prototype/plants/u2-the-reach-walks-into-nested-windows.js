// A PLANT of the one-order-of-undo plan: the walk of a page's keepers goes on into the windows standing on it
// It rides a runner's --prelude= rail: installed as soon as the classes it patches are in the page.
(function () {
  var needs = ['UndoHistory'];
  var timer = setInterval(function () {
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') return;
    clearInterval(timer);
    UndoHistory.keepersInReachOf = function (aWdgt) {
      var page = UndoHistory.pageOf(aWdgt);
      if (!page) return aWdgt.undoStamp ? [aWdgt] : [];
      var keepers = [page], holders = [page], holder;
      while ((holder = holders.pop())) {
        holder.children.forEach(function (child) {
          if (child === world.hand) return;
          if (child.undoStamp) keepers.push(child);
          holders.push(child);
        });
      }
      return keepers;
    };
    console.log('PLANT installed: u2-the-reach-walks-into-nested-windows.js');
  }, 2);
})();
