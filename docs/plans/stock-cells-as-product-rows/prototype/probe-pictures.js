'use strict';
// PICTURES OF A BUILD FOR THE REVIEW PAGE, by a real mouse on the software-canvas page (1920 x 880, dpr 1):
//   overflow.png  a Slides toolbar in a window that hugs it at (300, 10), its chevron clicked: the overflow menu
//   hover.png     the same toolbar in a window two cells wide, the pointer resting on the heart's cell
//   node probe-pictures.js --build=/abs/Fizzygum-builds/latest --out=/abs/dir
// A measurement, not a gate: exit 0 always.
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest')), OUT = arg('out', '.');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const errors = [];
  const open = async () => {
    const page = await browser.newPage();
    page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
    await page.setViewport({ width: 1920, height: 880, deviceScaleFactor: 1 });
    await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
    const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
    if (!boot.started) throw new Error(notStartedLine(boot));
    await page.evaluate(async () => { await world.parts.ensureAllLoaded(['authoring', 'maps']); for (const c of world.children.slice()) if (!(c instanceof ActivePointerWdgt)) c.fullDestroy(); });
    return page;
  };
  // 1. the overflow menu
  let page = await open();
  const chevron = await page.evaluate(() => {
    const win = world.openFrameHuggingPayload(new SlidesToolbarWdgt(), new Point(300, 10));
    return new Promise((res) => requestAnimationFrame(() => requestAnimationFrame(() => {
      let c; const walk = (w) => { if (!c && w instanceof OverflowChevronButtonWdgt) c = w; (w.children || []).forEach(walk); }; walk(win);
      res([Math.round(c.center().x), Math.round(c.center().y)]); })));
  });
  await page.mouse.move(chevron[0], chevron[1], { steps: 4 }); await page.mouse.down(); await page.mouse.up(); await sleep(600);
  await page.mouse.move(900, 700, { steps: 4 }); await sleep(300);
  await page.screenshot({ path: path.join(OUT, 'overflow.png'), clip: { x: 260, y: 0, width: 520, height: 880 } });
  await page.close();
  // 2. the hover name
  page = await open();
  const heart = await page.evaluate(() => {
    const toolbar = new SlidesToolbarWdgt(); const win = world.openFrameHuggingPayload(toolbar, new Point(20, 10)); win.setExtent(new Point(120, 760));
    return new Promise((res) => requestAnimationFrame(() => requestAnimationFrame(() => {
      const cell = toolbar.contents.childrenNotHandlesNorCarets().filter((c) => c.glassBoxItem && c.glassBoxItem() instanceof HeartIconWdgt)[0];
      res([Math.round(cell.center().x), Math.round(cell.center().y)]); })));
  });
  await page.mouse.move(heart[0] + 3, heart[1] + 3, { steps: 6 }); await sleep(2500);
  await page.screenshot({ path: path.join(OUT, 'hover.png'), clip: { x: 0, y: 0, width: 360, height: 620 } });
  await page.close();
  console.log('the build: ' + BUILD + '\nwrote overflow.png and hover.png to ' + OUT + '\nerrors: ' + (errors.length ? errors.slice(0, 4).join(' | ') : 'none'));
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });
