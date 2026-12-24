'use strict';
// SCENARIOS 2: WHAT A STEP KEEPS, across a page rescale. A slide's page lays what it holds out again from each
// child's proportional record when its window changes size.
//   node .scratch/undo-of-moves-and-resizes/scenarios2.js record|pixels      a move, the window resized, then the undo
//   node .scratch/undo-of-moves-and-resizes/scenarios2.js made-proto         the same on the prototype
//   node .scratch/undo-of-moves-and-resizes/scenarios2.js made               TODAY's product: a made widget undone, the window resized, then the redo
const { path, launch, protoPage, frames, drag, chord, shot } = require('./proto-lib.js');
const MODE = process.argv[2] || 'record';
(async () => {
  console.log('MODE: ' + MODE);
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: MODE !== 'made' });
    const MADE = MODE === 'made' || MODE === 'made-proto';
    await page.evaluate((mode) => {
      if (window.Proto && mode !== 'made-proto') Proto.opts.keep = mode;
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.rects = () => slides.workpiece().children.filter((c) => c instanceof RectangleWdgt);
      window.report = () => { const pg = slides.workpiece(); return 'page ' + pg.extent().toString() + ': ' + rects().map((c) => c.uniqueIDString() + ' box ' + c.position().subtract(pg.position()).toString() + ' ' + c.extent().toString() + ' fractions ' + [(c.left() - pg.left()) / pg.width(), (c.top() - pg.top()) / pg.height(), c.width() / pg.width(), c.height() / pg.height()].map((x) => x.toFixed(4)).join(' ') + ' record ' + (c.layoutSpec && c.layoutSpec.isStretchElement ? [c.layoutSpec.leftFraction, c.layoutSpec.topFraction, c.layoutSpec.rightFraction, c.layoutSpec.bottomFraction].map((x) => x.toFixed(6)).join(' ') : 'none')).join(' | '); };
    }, MODE);
    await frames(page, 8);
    const say = async (label) => console.log(label + '\n     ' + await page.evaluate(() => report()) + (MODE !== 'made' ? '\n     log: ' + await page.evaluate(() => Proto.log.splice(0).join(' | ')) : ''));
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    await drag(page, cell, [300, 260]);
    await say('0. a rectangle made on the page');
    if (MADE) {
      await chord(page, false);
      await say('1. Cmd+Z: it rests in the bin');
      await page.evaluate(() => { slides.setExtent(new Point(960, 700)); });
      await frames(page, 10);
      await say('2. the window resized to 960 by 700');
      await page.evaluate(() => { world.focusAsAClickOn ? 0 : 0; });
      await chord(page, true);
      await say('3. Shift+Cmd+Z: where the rectangle comes back (its fractions at step 0 are the truth)');
      await shot(page, path.join(__dirname, 'out', 's2-made-redone.png'));
    } else {
      const at = await page.evaluate(() => { const r = rects()[0]; const p = r.localPointToScreen(r.position().add(new Point(8, 8))); return [p.x, p.y]; });
      await drag(page, at, [at[0] + 220, at[1] + 90]);
      await say('1. the rectangle dragged across the page');
      await page.evaluate(() => { slides.setExtent(new Point(960, 700)); });
      await frames(page, 10);
      await say('2. the window resized to 960 by 700');
      await chord(page, false);
      await say('3. Cmd+Z: the rectangle back where it stood (its fractions at step 0 are the truth)');
      await shot(page, path.join(__dirname, 'out', 's2-' + MODE + '-undone.png'));
      await page.evaluate(() => { slides.setExtent(new Point(700, 520)); });
      await frames(page, 10);
      await say('4. the window resized back to 700 by 520 (its box at step 0 is the truth)');
      await chord(page, true);
      await say('5. Shift+Cmd+Z');
      await page.evaluate(() => { slides.setExtent(new Point(960, 700)); });
      await frames(page, 10);
      await page.evaluate(() => { slides.setExtent(new Point(700, 520)); });
      await frames(page, 10);
      await say('6. the window resized away and back (its box at step 1 is the truth)');
    }
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
