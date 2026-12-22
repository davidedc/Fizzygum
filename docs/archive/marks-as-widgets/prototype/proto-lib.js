'use strict';
// Shared by the marks-as-widgets prototype drivers: boot a page of the build, load the authoring part, inject
// the in-page prototype (proto-page.js) and install it. No source change anywhere.
const path = require('path');
const fs = require('fs');
const TESTS_REPO = path.resolve(__dirname, '..', '..');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const BUILD = path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const CONFIGS = {
  'sw@1': { file: 'index-sw.html', dpr: 1 }, 'sw@2': { file: 'index-sw.html', dpr: 2 },
  'native@1': { file: 'index.html', dpr: 1 }, 'native@2': { file: 'index.html', dpr: 2 },
};

async function launch() {
  return puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
}

// a booted page with the prototype installed; `errors` collects console and page errors
async function protoPage(browser, tag, viewport) {
  const cfg = CONFIGS[tag];
  if (!cfg) throw new Error('no configuration is called ' + tag);
  const errors = [];
  const page = await browser.newPage();
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 400)); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 400)));
  await page.setViewport({ width: (viewport && viewport.width) || 1400, height: (viewport && viewport.height) || 800, deviceScaleFactor: cfg.dpr });
  await page.goto('file://' + path.join(BUILD, cfg.file) + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await sleep(1000);
  await page.mouse.move(5, 5);
  await page.evaluate(async () => { await world.parts.ensureAllLoaded(['authoring']); });
  await page.addScriptTag({ path: path.join(__dirname, 'proto-page.js') });
  // SHEET_GROWS=1: off a drawing the mark's box grows with its stroke (the plan's design; it presumes the
  // feedback widget, since a preview is then no part of the mark's raster)
  const sheetGrows = !!process.env.SHEET_GROWS;
  await page.evaluate((sheetGrows) => {
    Proto.install();
    if (sheetGrows) { Proto.sheetGrows = true; Proto.feedbackAsWidget = true; }
    // the person is born with an empty hand in the proposal (the pointer): model it
    world.user.holdDrawingChoice('tool', undefined);
  }, sheetGrows);
  return { page, errors, cfg, tag };
}

// wait `n` animation frames in the page
const frames = (page, n) => page.evaluate((count) => new Promise((res) => { let k = 0; const f = () => { if (++k >= count) res(); else requestAnimationFrame(f); }; requestAnimationFrame(f); }), n || 3);

// a real pointer stroke through screen points [[x, y], ...]
async function mouseStroke(page, points, opts) {
  const steps = (opts && opts.steps) || 1;
  await page.mouse.move(points[0][0], points[0][1]);
  await frames(page, 2);
  await page.mouse.down();
  await frames(page, 2);
  for (const [x, y] of points.slice(1)) { await page.mouse.move(x, y, { steps }); await frames(page, 1); }
  await frames(page, 2);
  await page.mouse.up();
  await frames(page, 3);
}

async function shot(page, file, clip) {
  await frames(page, 3);
  await page.screenshot(Object.assign({ path: file }, clip ? { clip } : {}));
}

module.exports = { path, fs, TESTS_REPO, BUILD, sleep, CONFIGS, launch, protoPage, frames, mouseStroke, shot };
