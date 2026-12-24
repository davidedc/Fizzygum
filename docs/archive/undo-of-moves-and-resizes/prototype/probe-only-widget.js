'use strict';
// PROBE: a slide's ONLY widget dragged by hand on a window resized since, then undone; and the same with a second widget.
const { launch, protoPage, frames, drag, chord } = require('./proto-lib.js');
(async () => {
  const browser = await launch();
  try {
    for (const companion of [false, true]) {
      const { page, errors } = await protoPage(browser, {});
      const st = (l) => page.evaluate((l) => { const p = slides.workpiece(); return l + ': page ' + p.extent().toString() + ' | rect @' + R.position().subtract(p.position()).toString() + ' ' + R.extent().toString(); }, l);
      await page.evaluate((c) => { window.slides = world.openFrameWith(new SlideWdgt, new Point(900, 640), new Point(40, 40)); window.C = c; }, companion);
      await frames(page, 8);
      await page.evaluate(() => { const p = slides.workpiece(); if (C) p.embed(new RectangleWdgt(new Point(50, 50)), { at: p.position().add(new Point(30, 30)) }); window.R = new RectangleWdgt(new Point(200, 130)); p.embed(R, { at: p.position().add(new Point(240, 200)) }); });
      await frames(page, 6);
      console.log('--- companion=' + companion + '\n' + await st('0 made'));
      const grip = await page.evaluate(() => { const c = slides.resizer.localPointToScreen(slides.resizer.center()); return [Math.round(c.x), Math.round(c.y)]; });
      await drag(page, grip, [grip[0] - 200, grip[1] - 40]); await frames(page, 6);
      console.log(await st('1 window 200 narrower, 40 shorter'));
      const at = await page.evaluate(() => { const c = R.localPointToScreen(R.center()); return [Math.round(c.x), Math.round(c.y)]; });
      await drag(page, at, [at[0] + 80, at[1] + 30]); await frames(page, 6);
      console.log(await st('2 dragged by 80, 30'));
      await chord(page, false); await frames(page, 6);
      console.log(await st('3 Cmd+Z'));
      if (errors.length) console.log('errors ' + errors.slice(0, 3).join(' / '));
      await page.close();
    }
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED ' + e.stack); process.exit(1); });
