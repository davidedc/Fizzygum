'use strict';
// Is "a collapsed window holds no bands" observable? A Docs Maker (its text bar on top) collapsed, with and without the answer.
const L = require('../lib.js');
const crypto = require('crypto');
(async () => {
  for (const planted of [false, true]) {
    const browser = await L.launch();
    const { page, errors } = await L.protoPage(browser, { width: 1280, height: 760 });
    if (planted) await page.evaluate(() => { delete FrameWdgt.prototype.holdsEdgeBandsNow; });
    await page.evaluate(() => { window.DOC = world.openFrameWith(new DocumentWdgt, new Point(500, 400), new Point(100, 100)); });
    await L.frames(page, 8);
    const read = () => page.evaluate(() => { const b = DOC.edgeDocks().framesAt('top')[0]; return JSON.stringify({ box: [DOC.left(), DOC.top(), DOC.width(), DOC.height()].join(), band: [b.left(), b.top(), b.width(), b.height()].join(), bandVisible: b.isVisible, counts: DOC.edgeDocks().bandsAt('top').length, thick: DOC.edgeDocks().thicknessAt('top') }); });
    console.log(planted ? 'PLANTED' : 'AS BUILT', 'open     ', await read());
    await page.evaluate(() => { DOC.collapseButtonInBarPressed(); });
    await L.frames(page, 8);
    console.log(planted ? 'PLANTED' : 'AS BUILT', 'collapsed', await page.evaluate(() => DOC.contents.collapsed), await read());
    const shot = await page.screenshot({ clip: { x: 0, y: 0, width: 1280, height: 760 } });
    console.log('  screen hash', crypto.createHash('sha1').update(shot).digest('hex').slice(0, 12));
    require('fs').writeFileSync(__dirname + '/look/u1-collapsed-' + (planted ? 'planted' : 'built') + '.png', shot);
    console.log('  errors', JSON.stringify(errors));
    await browser.close();
  }
})().catch((e) => { console.error('PROBE FAILED', e); process.exit(1); });
