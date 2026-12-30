'use strict';
// CHECK THE PAGES TO TRY: each one boots, opens its scene (four windows) with no console error, and says whether the
// prototype is installed in it; one dock by hand on each prototype page; then a picture of the review page.
const L = require('./lib.js');
(async () => {
  const browser = await L.launch();
  for (const name of ['try-0-today', 'try-A-the-desktop-makes-room', 'try-B-a-band-stands-over-the-edge']) {
    const page = await browser.newPage(); const errors = [];
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
    page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
    await page.setViewport({ width: 1400, height: 820, deviceScaleFactor: 1 });
    await page.goto('file://' + L.path.join(__dirname, 'try', name + '.html'), { waitUntil: 'load', timeout: 120000 });
    await page.waitForFunction(() => typeof WorldWdgt !== 'undefined' && window.world instanceof WorldWdgt && world.children.filter((c) => c.isFrame && c.isFrame()).length >= 4, { timeout: 60000 });
    await L.frames(page, 10);
    const facts = await page.evaluate(() => ({ installed: !!(window.ScreenDocks && ScreenDocks.installed), windows: world.children.filter((c) => c.isFrame && c.isFrame()).length }));
    let docked;
    if (facts.installed) {
      const from = await page.evaluate(() => { const f = world.children.find((c) => c.isFrame && c.isFrame() && c.contents instanceof PaintToolbarWdgt); window.TB = f; const b = f.bar.bounds; return [Math.round(b.left() + 14), Math.round(b.top() + b.height() / 2)]; });
      await L.drag(page, from, [16, 400], { dwell: 900 });
      await L.frames(page, 8);
      docked = await page.evaluate(() => TB.layoutSpec && TB.layoutSpec.constructor.name + ':' + TB.layoutSpec.side);
    }
    await L.shot(page, L.path.join(__dirname, 'out', 'check-' + name + '.png'));
    console.log(name, JSON.stringify(facts), 'docked:', docked, 'errors:', errors.length, errors.slice(0, 3));
    await page.close();
  }
  const page = await browser.newPage();
  await page.setViewport({ width: 1280, height: 900, deviceScaleFactor: 1 });
  await page.goto('file://' + L.path.join(__dirname, 'review', 'index.html'), { waitUntil: 'load' });
  await page.screenshot({ path: L.path.join(__dirname, 'out', 'check-review-top.png') });
  await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight - 1500));
  await page.screenshot({ path: L.path.join(__dirname, 'out', 'check-review-table.png') });
  const broken = await page.evaluate(() => Array.from(document.images).filter((i) => !i.naturalWidth).map((i) => i.src));
  console.log('review page: images', await page.evaluate(() => document.images.length), 'broken', broken.length);
  await browser.close();
})().catch((e) => { console.error('CHECK FAILED', e); process.exit(1); });
