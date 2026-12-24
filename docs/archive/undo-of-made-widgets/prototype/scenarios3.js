'use strict';
// A REDONE WIDGET STILL FOLLOWS ITS PAGE: a slide's page records each child's place as fractions of itself, and
// a window resize lays them out again. Two fresh rectangles A and B; B is taken back and put back; the window is
// resized; both must keep their fractions of the page.   node .scratch/undo-of-made-widgets/scenarios3.js
const { path, launch, protoPage, frames, drag, chord, shot } = require('./proto-lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: true });
    await page.evaluate(() => {
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.fractions = () => { const pg = slides.workpiece(); return pg.children.filter((c) => c instanceof RectangleWdgt).map((c) => [(c.left() - pg.left()) / pg.width(), (c.top() - pg.top()) / pg.height(), c.width() / pg.width(), c.height() / pg.height()].map((v) => v.toFixed(4)).join(' ')).join('  |  ') + '   (page ' + pg.extent().toString() + ')'; };
    });
    await frames(page, 8);
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    await drag(page, cell, [300, 260]);
    await drag(page, cell, [560, 400]);
    console.log('A and B made:        ' + await page.evaluate(() => fractions()));
    await chord(page, false);
    console.log('Cmd+Z (B taken back): ' + await page.evaluate(() => fractions()));
    await chord(page, true);
    console.log('Shift+Cmd+Z:          ' + await page.evaluate(() => fractions()));
    await page.evaluate(() => { slides.setExtent(new Point(960, 700)); });
    await frames(page, 10);
    console.log('window resized:       ' + await page.evaluate(() => fractions()));
    await page.evaluate(() => { slides.setExtent(new Point(700, 520)); });
    await frames(page, 10);
    console.log('window resized back:  ' + await page.evaluate(() => fractions()));
    await shot(page, path.join(__dirname, 'out', 's3-resized.png'));
    console.log('errors: ' + errors.length + (errors.length ? ' ' + errors[0] : ''));
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
