'use strict';
// Shared by the screen-docks prototype drivers: boot a page of the build, load the authoring part, inject the
// in-page prototype (screen-dock-plant.js) with its options. No source change anywhere.
const path = require('path');
const fs = require('fs');
const TESTS_REPO = path.resolve(__dirname, '..', '..');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const BUILD = process.env.SCREEN_DOCKS_BUILD || path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function launch() {
  return puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
}

// opts: {proto: {inset, room, offer} | undefined, page: 'index.html' | 'index-sw.html', width, height}
async function protoPage(browser, opts) {
  opts = opts || {};
  const errors = [];
  const page = await browser.newPage();
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 600)); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 600)));
  await page.setViewport({ width: opts.width || 1280, height: opts.height || 760, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, opts.page || 'index.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await sleep(1000);
  await page.mouse.move(600, 500);
  await page.evaluate(async () => { await world.parts.ensureAllLoaded(['authoring']); });
  if (opts.proto) {
    await page.evaluate((o) => { window.SCREEN_DOCK_AUTO = false; window.SCREEN_DOCK_OPTS = o; }, opts.proto);
    await page.addScriptTag({ path: path.join(__dirname, 'screen-dock-plant.js') });
    await page.evaluate(() => { ScreenDocks.install(); });
  }
  return { page, errors };
}

const frames = (page, n) => page.evaluate((count) => new Promise((res) => { let k = 0; const f = () => { if (++k >= count) res(); else requestAnimationFrame(f); }; requestAnimationFrame(f); }), n || 3);

// drag from a point to a point, holding still at the end for `dwell` ms before the release (a frame arms by a dwell)
async function drag(page, from, to, opts) {
  opts = opts || {};
  await page.mouse.move(from[0], from[1]);
  await frames(page, 2);
  await page.mouse.down();
  await frames(page, 2);
  await page.mouse.move(to[0], to[1], { steps: opts.steps || 12 });
  await frames(page, 3);
  if (opts.dwell) await sleep(opts.dwell);
  if (opts.beforeRelease) await opts.beforeRelease();
  await page.mouse.up();
  await frames(page, 6);
}
async function shot(page, file, clip) { await frames(page, 3); await page.screenshot(clip ? { path: file, clip } : { path: file }); }

module.exports = { path, fs, TESTS_REPO, BUILD, sleep, launch, protoPage, frames, drag, shot };
