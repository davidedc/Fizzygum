'use strict';
// Shared by the plan's probes: boot a page (index.html) of the build NODE_CELL_BUILD names, or of the build beside the
// tests repository this file stands in. Copy the probes into a folder two levels under the tests repository
// (Fizzygum-tests/.scratch/<any name>/) to run them: Node finds puppeteer and the headless driver from there.
// No source change anywhere.
const path = require('path');
const fs = require('fs');
const TESTS_REPO = path.resolve(__dirname, '..', '..');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const BUILD = process.env.NODE_CELL_BUILD || path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function launch() {
  return puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
}

async function bootPage(browser, opts) {
  const errors = [];
  const page = await browser.newPage();
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 500)); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 500)));
  await page.setViewport({ width: 1000, height: 640, deviceScaleFactor: 2 });
  await page.goto('file://' + path.join(BUILD, 'index.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await sleep(800);
  await page.mouse.move(5, 5);
  await page.evaluate(async () => { await world.parts.ensureAllLoaded(['authoring', 'spreadsheet', 'patch-programming-experimental']); });
  return { page, errors };
}

const frames = (page, n) => page.evaluate((count) => new Promise((res) => { let k = 0; const f = () => { if (++k >= count) res(); else requestAnimationFrame(f); }; requestAnimationFrame(f); }), n || 3);
async function click(page, at) {
  await page.mouse.move(at[0], at[1]); await frames(page, 2);
  await page.mouse.down(); await frames(page, 2);
  await page.mouse.up(); await frames(page, 4);
}
async function shot(page, file, clip) { await frames(page, 3); await page.screenshot(clip ? { path: file, clip } : { path: file }); }

module.exports = { path, fs, TESTS_REPO, BUILD, sleep, launch, bootPage, frames, click, shot };
