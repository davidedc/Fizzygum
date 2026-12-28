'use strict';
// shared by this folder's probes: one page of a build's index-sw.html, its errors kept
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
async function openPage(browser) {
  const page = await browser.newPage(); page.errors = [];
  page.on('pageerror', (e) => page.errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  page.on('console', (m) => { if (m.type() === 'error') page.errors.push(m.text().slice(0, 300)); });
  await page.setViewport({ width: 1600, height: 880, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await page.evaluate(async () => {
    await world.parts.ensureAllLoaded(['authoring', 'maps', 'plots']);
    window.frames = (n) => new Promise((res) => { const f = () => (n-- > 0 ? requestAnimationFrame(f) : res()); f(); });
    window.name1 = (w) => w ? w.constructor.name + '#' + w.instanceNumericID : 'none';
    window.find = (root, p) => { let r; const walk = (w) => { if (r) return; if (p(w)) { r = w; return; } (w.children || []).forEach(walk); }; walk(root); return r; };
    window.all = (root, p) => { const r = []; const walk = (w) => { if (p(w)) r.push(w); (w.children || []).forEach(walk); }; walk(root); return r; };
    window.screenCentre = (w) => { const p = w.localPointToScreen ? w.localPointToScreen(w.center()) : w.center(); return { x: p.x, y: p.y }; };
  });
  return page;
}
const launch = () => puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
const settle = (page, n = 12) => page.evaluate((k) => frames(k), n);
async function drag(page, a, b, hold = 0) {
  await page.mouse.move(a.x, a.y); await settle(page, 4); await page.mouse.down(); await settle(page, 3);
  for (let i = 1; i <= 12; i++) { await page.mouse.move(a.x + (b.x - a.x) * i / 12, a.y + (b.y - a.y) * i / 12); await settle(page, 2); }
  if (hold) await new Promise((r) => setTimeout(r, hold));
  await settle(page, 4); await page.mouse.up(); await settle(page, 12);
}
async function click(page, a) { await page.mouse.move(a.x, a.y); await settle(page, 4); await page.mouse.down(); await settle(page, 2); await page.mouse.up(); await settle(page, 12); }
// where a probe writes its pictures: --out-dir=, else the system's temporary folder (never this one)
const OUT = arg('out-dir', require('os').tmpdir());
module.exports = { path, fs, arg, OUT, BUILD, openPage, launch, settle, drag, click, TESTS_REPO };
