'use strict';
// PICTURES for the review page, on TODAY's build (read-only): a Slides window turned 30 degrees, a text box and a
// heart placed (a) as today's click places them (the content's smartPlace, a plain add) and (b) handed to the
// window's receiver of drops through Widget.embed at the same place.
//   node probe-turned-picture.js <abs dir of a dev build> <abs out dir>
const path = require('path');
const TESTS_REPO = (() => { const fs = require('fs'); for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const errors = [];
  for (const way of ['today', 'embed']) {
    const page = await browser.newPage(); await page.setViewport({ width: 900, height: 640 });
    page.on('pageerror', (e) => errors.push('pageerror: ' + e.message)); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
    await page.goto('file://' + path.join(process.argv[2], 'index.html'));
    for (let i = 0; i < 200 && !(await page.evaluate(() => !!(window.world && world.parts && world.children && world.children.length > 3))); i++) await sleep(250);
    await page.evaluate(() => new Promise((done) => world.parts.whenAllLoaded(['authoring'], done)));
    await sleep(500);
    console.log(way + ': ' + await page.evaluate(async (way) => {
      const wait = (ms) => new Promise((r) => setTimeout(r, ms));
      for (const c of world.children.slice()) if (!(c instanceof FrameWdgt) && c.constructor.name.indexOf('Icon') < 0) { }
      const before = world.children.slice(); world.openFrameWith(new SlideWdgt(), new Point(460, 340), new Point(230, 150)); await wait(400);
      const f = world.children.filter((c) => !before.includes(c) && c.isFrame && c.isFrame())[0];
      f.setRotationDegrees(30); await wait(400);
      const container = f.contents, r = f.dropReceiverForPointsOnMyBody(), stub = { bringToForeground: () => {} };
      const chain = (w) => { const c = []; for (let p = w.parent; p && p !== world; p = p.parent) c.push(p.constructor.name); return c.join(' < '); };
      const out = [];
      for (const [name, dx] of [['text box', -90], ['heart', 110]]) {
        const made = ProductCatalog.tableOffering(name) ? ProductCatalog.make(ProductCatalog.tableOffering(name), name) : new HeartIconWdgt();
        if (!ProductCatalog.tableOffering(name)) made.setExtent(new Point(80, 80));
        const at = container.center().round().subtract(made.extent().floorDivideBy(2)).add(new Point(dx, 0));
        if (way === 'today') { made._applyMoveTo(at); container.add(made); } else r.embed(made, { at: at });
        out.push(name + ' holders: ' + chain(made));
      }
      await wait(600);
      return out.join(' | ');
    }, way));
    await sleep(600);
    await page.screenshot({ path: path.join(process.argv[3], 'turned-' + way + '.png') });
    await page.close();
  }
  console.log('errors: ' + JSON.stringify(errors.slice(0, 4)));
  await browser.close();
})();
