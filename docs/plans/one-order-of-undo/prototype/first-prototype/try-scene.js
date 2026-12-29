// THE SCENE of the pages to try (make-try.js): once the world stands, a Slides window with a text box, two rectangles
// and a plain panel on its page, so the undo keys can be tried at once. Nothing here changes how the product behaves:
// each widget is put on the page as a program puts one (no step is recorded for it).
;(function () {
  var polls = 0;
  var timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); return; }
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt) || !world.parts) return;
    clearInterval(timer);
    var build = function () {
      var slides = world.openFrameWith(new SlideWdgt, new Point(760, 560), new Point(330, 60));
      var page = slides.workpiece();
      var at = function (x, y) { return page.position().add(new Point(x, y)); };
      var title = TextWdgt.textBox('Title', { fontSize: 36, color: Color.BLACK });
      page.embed(title, { at: at(40, 30) });
      title.setExtent(new Point(250, 56));
      page.embed(new RectangleWdgt(new Point(120, 80), Color.create(205, 110, 110)), { at: at(40, 140) });
      page.embed(new RectangleWdgt(new Point(120, 80), Color.create(110, 130, 205)), { at: at(200, 140) });
      var panel = new PanelWdgt();
      page.embed(panel, { at: at(380, 120) });
      panel.setExtent(new Point(240, 170));
      panel.setColor(Color.create(214, 226, 240));
      panel.embed(new RectangleWdgt(new Point(60, 40), Color.create(120, 180, 120)), { at: panel.position().add(new Point(20, 20)) });
      window.TRY_SCENE = { page: page };
    };
    setTimeout(function () {
      Promise.resolve(world.parts.ensureAllLoaded(['authoring'])).then(build).catch(function (e) { console.error('TRY_SCENE_FAILED ' + (e && e.stack || e)); });
    }, 1500);
  }, 10);
})();
