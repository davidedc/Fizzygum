'use strict';
// person-keys.js -- what a PERSON gets from Delete and the arrows with an item selected on a slide: the product
// page (index-sw.html), the real clock, real pointer and key events from the browser, no test playing.
//   node person-keys.js [--build=/abs/Fizzygum-builds/latest] [--prelude=/abs/plant.js]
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
const PRELUDE = arg('prelude', '');
const wait = (ms) => new Promise((res) => setTimeout(res, ms));

(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
  const errors = [];
  const page = await browser.newPage();
  let acts = 0;
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); else if (/FOCUS_KEYS acted/.test(m.text())) acts++; });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  if (PRELUDE) await page.evaluateOnNewDocument(fs.readFileSync(PRELUDE, 'utf8'));
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await wait(500);
  console.log('prelude: ' + (PRELUDE ? path.basename(PRELUDE) : '(none: the build as it is)'));
  const fixture = await page.evaluate(() => {
    window.S = {};
    S.slides = world.openFrameWith(new SlideWdgt(), new Point(700, 520), new Point(20, 40));
    S.page = S.slides.workpiece();
    S.r = new RectangleWdgt(new Point(120, 80), Color.create(120, 160, 230));
    S.page.add(S.r);
    S.r.moveTo(S.page.position().add(new Point(200, 150)));
    S.onDesk = new RectangleWdgt(new Point(120, 80), Color.create(230, 130, 120));
    world.add(S.onDesk);
    S.onDesk.moveTo(new Point(900, 500));
    S.read = () => {
      const at = (w, s) => w.position().subtract(s.position()).toString();
      const where = (w, s) => world.binContents().indexOf(w) >= 0 ? 'IN THE BIN' : (w.parent === s ? 'at ' + at(w, s) : 'elsewhere');
      const f = world.editorFocusWdgt, ring = world._widgetBeingEdited();
      return 'slide item ' + where(S.r, S.page) + ' | desktop item ' + where(S.onDesk, world) +
        ' | page undo/redo ' + S.page.canUndo() + '/' + S.page.canRedo() + ' | desk undo/redo ' + world.canUndo() + '/' + world.canRedo() +
        ' | focus ' + (f ? f.constructor.name : 'none') + ' | ring on ' + (ring ? ring.constructor.name : 'nothing');
    };
    const c = (w) => { const p = w.center(); return { x: p.x, y: p.y }; };
    return { family: world.user.keyboardFamily, editMode: S.slides.isInEditMode(), item: c(S.r), desk: c(S.onDesk), bare: { x: 1300, y: 700 } };
  });
  const chord = fixture.family === 'mac' ? 'Meta' : 'Control';
  console.log('keyboard family: ' + fixture.family + '; the slide in edit mode: ' + fixture.editMode);
  const read = async (label) => { await wait(250); console.log(label.padEnd(58, '.') + ' ' + await page.evaluate(() => S.read())); };
  const press = async (key, mods = []) => { for (const m of mods) await page.keyboard.down(m); await page.keyboard.press(key); for (const m of mods.slice().reverse()) await page.keyboard.up(m); };
  await wait(300);
  await read('the fixture');
  await page.mouse.click(fixture.item.x, fixture.item.y);
  await read('a click on the slide item');
  await press('ArrowRight'); await press('ArrowRight'); await press('ArrowRight');
  await read('ArrowRight x 3');
  await press('ArrowDown', ['Shift']);
  await read('Shift+ArrowDown');
  await press('z', [chord]);
  await read('undo');
  await press('z', [chord]);
  await read('undo');
  await press('Delete');
  await read('Delete');
  await press('z', [chord]);
  await read('undo');
  await page.mouse.click(fixture.item.x, fixture.item.y);
  await read('a click on the slide item again');
  await press('Backspace');
  await read('Backspace');
  await press('z', [chord]);
  await read('undo');
  await press('z', ['Shift', chord]);
  await read('redo');
  await press('z', [chord]);
  await read('undo');
  await page.mouse.click(fixture.desk.x, fixture.desk.y);
  await read('a click on the desktop item (no ring there)');
  await press('Delete'); await press('ArrowRight');
  await read('Delete, then ArrowRight');
  if (PRELUDE) console.log('the prelude said it acted: ' + acts + ' time(s)');
  console.log('page errors: ' + (errors.length ? '\n  ' + errors.join('\n  ') : 'none'));
  await browser.close();
})().catch((e) => { console.error('PROBE FAILED: ' + e.message); process.exit(0); });
