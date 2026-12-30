// THE SCENE of the pages to try (make-try.js): once the world stands, a paint toolbox and a text toolbar, each in its
// window, a Slides window and a Docs window, so a dock at a screen edge can be tried at once. Nothing here changes
// how the product behaves: each window is opened as a program opens one.
;(function () {
  var polls = 0;
  var timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); return; }
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt) || !world.parts) return;
    clearInterval(timer);
    var build = function () {
      world.openFrameHuggingPayload((new PaintToolbarWdgt).inAWindowOfMyOwn(), new Point(330, 130));
      world.openFrameHuggingPayload((new TextToolbarWdgt).inAWindowOfMyOwn(), new Point(440, 130));
      world.openFrameWith(new SlideWdgt, new Point(470, 380), new Point(510, 130));
      world.openFrameWith(new DocumentWdgt, new Point(300, 360), new Point(1000, 220));
    };
    setTimeout(function () {
      Promise.resolve(world.parts.ensureAllLoaded(['authoring'])).then(build).catch(function (e) { console.error('TRY_SCENE_FAILED ' + (e && e.stack || e)); });
    }, 1500);
  }, 10);
})();
