'use strict';
// MEASURED claims of the docs: a window dragged over a desktop band stays where it is dropped; the two stack as windows do;
// and EdgeDocks is no browser global.
const L = require('../lib.js');
(async () => {
  const browser = await L.launch();
  const blank = await browser.newPage();
  console.log('on a blank page:', await blank.evaluate(() => JSON.stringify({ EdgeDocks: 'EdgeDocks' in window, EdgeDockLayoutSpec: 'EdgeDockLayoutSpec' in window })));
  await blank.close();
  const { page, errors } = await L.protoPage(browser, { width: 1280, height: 760 });
  await page.evaluate(() => {
    window.TB = world.openFrameHuggingPayload(new PaintToolbarWdgt, new Point(600, 100));
    window.WIN = world.openFrameWith(new PanelWdgt, new Point(300, 200), new Point(500, 300));
    world.add(TB, { dockSide: 'left' });
  });
  await L.frames(page, 8);
  const rd = () => page.evaluate(() => JSON.stringify({ band: [TB.left(), TB.top(), TB.width(), TB.height()].join(), win: [WIN.left(), WIN.top(), WIN.width(), WIN.height()].join(), room: world.workArea().toString(), winOverBand: WIN.bounds.intersects ? WIN.bounds.intersects(TB.bounds) : 'n/a', order: world.children.indexOf(WIN) > world.children.indexOf(TB) ? 'window in front' : 'band in front', top: world.topWdgtSuchThat ? 'n/a' : 'n/a' }));
  console.log('docked   ', await rd());
  const g = await page.evaluate(() => { const b = WIN.bar; return [Math.round(b.left() + 120), Math.round(b.top() + 10)]; });
  await L.drag(page, g, [140, 210], {}); await L.frames(page, 8);
  console.log('dragged  ', await rd());
  // press the band's strip: does it come in front of the window?
  const s = await page.evaluate(() => [Math.round(TB.bar.left() + 20), Math.round(TB.bar.bottom() - 6)]);
  await page.mouse.move(s[0], s[1]); await page.mouse.down(); await page.mouse.up(); await L.frames(page, 8);
  console.log('band pressed', await rd());
  console.log('errors', JSON.stringify(errors));
  await browser.close();
})().catch((e) => { console.error('PROBE FAILED', e); process.exit(1); });
