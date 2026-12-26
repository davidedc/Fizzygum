'use strict';
// nested-window-keys.js -- a window nested on a slide's page being edited: what does a click on its title, and on
// its content, leave selected, and do Delete and an arrow then act? (the keys-to-the-focus plan, §11 item 5)
// The product page (index-sw.html), the real clock, real pointer and key events from the browser, no test playing.
//   node nested-window-keys.js [--build=/abs/Fizzygum-builds/latest]
// It reads; it changes nothing but the page it boots. Exit 0 always (a measurement, not a gate).
const path = require('path');
const fs = require('fs');
// It loads the tests repository's Puppeteer and driver by path: it finds Fizzygum-tests above it, or beside a folder
// above it (so it runs from the plan's folder as it stands).
const TESTS_REPO = (() => {
  for (let dir = __dirname; dir !== path.dirname(dir); dir = path.dirname(dir)) {
    for (const c of [dir, path.join(dir, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c;
  }
  throw new Error('no Fizzygum-tests above this folder');
})();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const arg = (name, fallback) => { const a = process.argv.find((x) => x.startsWith('--' + name + '=')); return a ? a.slice(name.length + 3) : fallback; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
const wait = (ms) => new Promise((res) => setTimeout(res, ms));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const errors = [];
  const page = await browser.newPage();
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await wait(500);
  const fx = await page.evaluate(() => {
    window.S = {};
    S.slides = world.openFrameWith(new SlideWdgt(), new Point(700, 520), new Point(20, 40));
    S.page = S.slides.workpiece();
    S.nested = world.openFrameWith(new RectangleWdgt(new Point(100, 80), Color.create(240, 220, 150)), new Point(240, 180), new Point(1000, 100));
    S.page.embed(S.nested, { at: S.page.position().add(new Point(120, 120)) });
    S.read = () => {
      const f = world.editorFocusWdgt, ring = world._widgetBeingEdited();
      const name = (w) => !w ? 'nothing' : (w === S.nested ? 'THE NESTED WINDOW' : (w === S.nested.contents ? "the nested window's content" : (w === S.page ? 'the page' : w.constructor.name)));
      const verb = (k) => String(world.focusVerbForKey(k, k, false, false, false, false));
      return 'nested window ' + (world.binContents().indexOf(S.nested) >= 0 ? 'IN THE BIN' : (S.nested.parent === S.page ? 'on the page at ' + S.nested.position().subtract(S.page.position()).toString() : 'elsewhere')) +
        ' | focus ' + name(f) + ' | ring on ' + name(ring) + ' | Delete reads as ' + verb('Delete') + ', ArrowRight as ' + verb('ArrowRight') + ' | page undo ' + S.page.canUndo();
    };
    const mid = (r) => ({ x: Math.round((r.left() + r.right()) / 2), y: Math.round((r.top() + r.bottom()) / 2) });
    const b = S.nested.boundingBox();
    return { editMode: S.slides.isInEditMode(), parentIsPage: S.nested.parent === S.page,
      title: { x: Math.round((b.left() + b.right()) / 2), y: b.top() + 14 }, content: mid(S.nested.contents.boundingBox()) };
  });
  console.log('the slide in edit mode: ' + fx.editMode + '; the window stands on the page: ' + fx.parentIsPage);
  const read = async (label) => { await wait(250); console.log(label.padEnd(46, '.') + ' ' + await page.evaluate(() => S.read())); };
  await wait(300);
  await read('the fixture');
  await page.mouse.click(fx.title.x, fx.title.y);
  await read('a click on the nested window\'s title');
  await page.keyboard.press('ArrowRight');
  await read('ArrowRight');
  await page.keyboard.press('Delete');
  await read('Delete');
  await page.mouse.click(fx.content.x, fx.content.y);
  await read('a click on the nested window\'s content');
  await page.keyboard.press('ArrowRight');
  await read('ArrowRight');
  await page.keyboard.press('Delete');
  await read('Delete');
  console.log('page errors: ' + (errors.length ? '\n  ' + errors.join('\n  ') : 'none'));
  await browser.close();
})().catch((e) => { console.error('PROBE FAILED: ' + e.message); process.exit(0); });
