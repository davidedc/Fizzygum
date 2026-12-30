'use strict';
const L = require('../lib.js');
(async () => {
  const browser = await L.launch();
  const { page, errors } = await L.protoPage(browser, { width: 1600, height: 880 });
  await page.evaluate(() => { window.TWO = world.openFrameHuggingPayload(new DashboardsToolbarWdgt, new Point(1000, 20)); });
  await L.frames(page, 6);
  for (const e of [[114, 300], [420, 120], [420, 130], [420, 140], [420, 150], [420, 170]]) {
    await page.evaluate((w, h) => { TWO.setExtent(new Point(w, h)); }, e[0], e[1]);
    await L.frames(page, 6);
    console.log(e.join('x'), await page.evaluate(() => { const g = TWO.contents.contents; const cells = g.childrenNotHandlesNorCarets().filter((c) => c !== g.overflowChevron && c.isVisible); const d = (a) => a.filter((v, i) => a.indexOf(v) === i).length; return JSON.stringify({ box: TWO.width() + 'x' + TWO.height(), payload: TWO.contents.width() + 'x' + TWO.contents.height(), bar: TWO.bar.width() + 'x' + TWO.bar.height(), cols: d(cells.map((c) => c.left())), rows: d(cells.map((c) => c.top())), depthAsIStand: TWO.contents.depthInCellsAsIStand() }); }));
  }
  console.log('errors', JSON.stringify(errors));
  await browser.close();
})().catch((e) => { console.error('PROBE FAILED', e); process.exit(1); });
