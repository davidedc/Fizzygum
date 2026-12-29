'use strict';
// Shared by the undo-of-moves-and-resizes prototype drivers: boot a page of the build, load the authoring part, and (when
// asked) inject the in-page prototype (proto-page.js) and install it. No source change anywhere.
const path = require('path');
const fs = require('fs');
const TESTS_REPO = path.resolve(__dirname, '..', '..');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const BUILD = process.env.ONE_HISTORY_BUILD || path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function launch() {
  return puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
}

async function protoPage(browser, opts) {
  const errors = [];
  const page = await browser.newPage();
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 500)); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 500)));
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await sleep(1000);
  await page.mouse.move(5, 5);
  await page.evaluate(async () => { await world.parts.ensureAllLoaded(['authoring']); });
  if (opts && opts.proto) {
    await page.addScriptTag({ path: path.join(__dirname, 'one-order-plant.js') });
    await page.evaluate(() => { OneOrder.install(); });
  }
  return { page, errors };
}

const frames = (page, n) => page.evaluate((count) => new Promise((res) => { let k = 0; const f = () => { if (++k >= count) res(); else requestAnimationFrame(f); }; requestAnimationFrame(f); }), n || 3);

async function drag(page, from, to, opts) {
  const steps = (opts && opts.steps) || 8;
  await page.mouse.move(from[0], from[1]);
  await frames(page, 2);
  await page.mouse.down();
  await frames(page, 2);
  await page.mouse.move(to[0], to[1], { steps });
  await frames(page, 3);
  if (opts && opts.holdFrames) await frames(page, opts.holdFrames);
  await page.mouse.up();
  await frames(page, 4);
}
async function click(page, at) {
  await page.mouse.move(at[0], at[1]);
  await frames(page, 2);
  await page.mouse.down();
  await frames(page, 2);
  await page.mouse.up();
  await frames(page, 4);
}
async function chord(page, shift) {
  await page.keyboard.down('Meta');
  if (shift) await page.keyboard.down('Shift');
  await page.keyboard.press('z');
  if (shift) await page.keyboard.up('Shift');
  await page.keyboard.up('Meta');
  await frames(page, 4);
}
async function shot(page, file) { await frames(page, 3); await page.screenshot({ path: file }); }

module.exports = { path, fs, TESTS_REPO, BUILD, sleep, launch, protoPage, frames, drag, click, chord, shot };
