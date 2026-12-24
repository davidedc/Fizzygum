'use strict';
// A MOVED WIDGET ON A TURNED WINDOW IS NO NEW WIDGET. A widget that stands on the page of a turned Slides window
// is picked out of it into a FRESH island, and that island stands nowhere when the hand grabs it
// (Widget._pickOutRotatedFigureNoSettle). Read by the lifted figure's own parent ("parent"), the hand would take
// the move for a new widget and tell the surface it lands on; read on the widget seen through the island
// ("bare", the plan's rule), it does not.
//   node .scratch/undo-of-made-widgets/scenarios4.js bare|parent
const { launch, protoPage, frames, drag } = require('./proto-lib.js');
const RULE = process.argv[2] === 'parent' ? 'parent' : 'bare';
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: true });
    console.log('rule: ' + RULE);
    await page.evaluate((rule) => {
      Proto.newRule = rule;
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.constructor.name) : 'nothing');
      window.centreOf = (c) => { const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.listOf = (s) => { const h = s._markHistory; return h ? '[' + h.undoMarks.map((m) => m.constructor.name).join(', ') + ']' : 'none'; };
      const pg = slides.workpiece();
      window.old = new RectangleWdgt(new Point(120, 80), Color.create(200, 120, 120));
      pg.embed(old, { at: pg.position().add(new Point(180, 140)) });
    }, RULE);
    await frames(page, 8);
    const state = (label) => page.evaluate((l) => {
      const log = Proto.log.splice(0).join(' | ');
      return l + ': it stands on ' + name_(old._parentThroughIslands()) + '; the page\'s history ' + listOf(slides.workpiece()) + ', the desktop\'s ' + listOf(world) + (log ? '\n      log: ' + log : '');
    }, label);
    console.log(await state('0. a rectangle a program put on the page (no step)'));
    await page.evaluate(() => { slides.setRotationDegrees(20); });
    await frames(page, 10);
    console.log(await state('1. the window turned by 20 degrees'));
    let at = await page.evaluate(() => centreOf(old));
    await drag(page, at, [at[0] + 70, at[1] + 40]);
    console.log(await state('2. the rectangle dragged within the turned page'));
    at = await page.evaluate(() => centreOf(old));
    await drag(page, at, [1250, 690]);
    console.log(await state('3. the rectangle carried to the desktop'));
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
