'use strict';
// person-scenario.js -- MEASURES what a PERSON is shown of a tooltip: the product page (index-sw.html), the real
// clock, real pointer events from the browser, no test playing. That is the path no SystemTest runs on a build
// where a tooltip forks on "a test is playing". It builds a window, then a rectangle carrying a toolTipMessage,
// and reads the tips on the desktop (the world's ToolTipWdgt children) after each act:
//   mouse   a rest; the widget moved by a program under the still pointer; a window raised while the tip shows;
//           a click, the pointer staying; a button held over the widget (pressed elsewhere), and its release
//   moving  a mouse that keeps moving about within the widget for 0.9 s, then stops; then moves again, the tip showing
//   finger  a tap on the widget, read after the finger has gone
//   nested  a carrier inside a carrier: the pointer on the inner, then on the outer alone (a mouse)
// It runs on a build of today's tree and on one carrying the plan's edits alike, and prints one line per reading.
//
//   node person-scenario.js [--build=/abs/Fizzygum-builds/latest] [--prelude=/abs/plant.js]
//
// --prelude installs a page script at document start, as the runners' plant rail does; what it says by
// console.error is listed under "page errors" (the nested-carriers census plant's control: it must speak here).
//
// It reads; it changes nothing but the page it boots. Exit 0 always (a measurement, not a gate).
const path = require('path');
const fs = require('fs');
// the tests repository: the nearest folder above this file that holds the runners' driver (Node resolves a
// require from the script's own folder, so this file runs from anywhere under Fizzygum-tests/.scratch/)
const TESTS_REPO = (() => {
  for (let dir = __dirname; dir !== path.dirname(dir); dir = path.dirname(dir)) {
    if (fs.existsSync(path.join(dir, 'scripts', 'lib', 'headless-driver.js'))) return dir;
  }
  throw new Error('run this from a folder under Fizzygum-tests (for example Fizzygum-tests/.scratch/tooltip-run/)');
})();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const arg = (name, fallback) => { const a = process.argv.find((x) => x.startsWith('--' + name + '=')); return a ? a.slice(name.length + 3) : fallback; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
const PRELUDE = arg('prelude', '');
const wait = (ms) => new Promise((res) => setTimeout(res, ms));

const ON = { x: 380, y: 330 };        // inside the carrier, clear of the window
const BARE = { x: 900, y: 600 };      // bare desktop
const BESIDE = { x: 250, y: 330 };    // bare desktop, left of the carrier

async function bootedPage(browser, errors) {
  const page = await browser.newPage();
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1, hasTouch: true });
  if (PRELUDE) await page.evaluateOnNewDocument(fs.readFileSync(PRELUDE, 'utf8'));
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await wait(500);
  await page.evaluate(() => {
    window.S = {};
    S.win = new FrameWdgt();
    world.add(S.win);
    S.win.setExtent(new Point(220, 140));
    S.win.moveTo(new Point(450, 240));
    S.carrier = new RectangleWdgt(new Point(160, 60), Color.create(120, 160, 200));
    S.carrier.toolTipMessage = 'what a rest shows';
    S.carrier.moveTo(new Point(300, 300));
    world.add(S.carrier);
    // the tips on the desktop, each as: its words @ where its bottom left stands from its widget's top right
    window.tips = () => {
      const all = world.children.filter((c) => c instanceof ToolTipWdgt && !c.destroyed);
      if (!all.length) return 'none';
      return all.map((t) => {
        const from = t.bottomLeft().subtract(t.widgetInvokingThis.topRight());
        return JSON.stringify(String(t.contents)) + ' @ ' + from.x + ',' + from.y;
      }).join(' ; ');
    };
    window.tipOverWindow = () => {
      const t = world.children.find((c) => c instanceof ToolTipWdgt && !c.destroyed);
      return t ? String(world.children.indexOf(t) > world.children.indexOf(S.win)) : 'no tip';
    };
  });
  await wait(300);
  return page;
}

(async () => {
  console.log('build: ' + BUILD);
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
  const errors = [];
  const say = (what, value) => console.log((what + ' ').padEnd(78, '.') + ' ' + value);

  // ---- a mouse ----
  let page = await bootedPage(browser, errors);
  const read = () => page.evaluate(() => tips());
  await page.mouse.move(BARE.x, BARE.y);
  await page.mouse.move(ON.x, ON.y, { steps: 8 });
  await wait(150);
  say('mouse: 150 ms after coming onto the widget', await read());
  await wait(850);
  say('mouse: 1 s after coming onto it, never having moved again', await read());
  await page.evaluate(() => S.carrier.moveTo(new Point(320, 290)));
  await wait(300);
  say('mouse: the widget moved 20,-10 by a program, the pointer still on it', await read());
  await page.evaluate(() => S.win.bringToForeground());
  await wait(300);
  say('mouse: a window raised while the tip shows: the tip is over the window', await page.evaluate(() => tipOverWindow()));
  await page.mouse.down();
  await page.mouse.up();
  await wait(1000);
  say('mouse: 1 s after a click on the widget, the pointer still there', await read());
  await page.mouse.move(BESIDE.x, BESIDE.y, { steps: 6 });
  await wait(200);
  await page.mouse.down();
  await page.mouse.move(ON.x, ON.y, { steps: 8 });
  await wait(1000);
  say('mouse: a button pressed beside the widget and held 1 s over it', await read());
  await page.mouse.up();
  await wait(1000);
  say('mouse: 1 s after that button is released over the widget', await read());
  await page.close();

  // ---- a mouse that keeps moving about within the widget, then stops ----
  page = await bootedPage(browser, errors);
  await page.mouse.move(BARE.x, BARE.y);
  await page.mouse.move(330, 330, { steps: 6 });
  for (let i = 1; i <= 15; i++) { await page.mouse.move(330 + (i % 2 ? 90 : 0) + i, 330 + (i % 3)); await wait(60); }
  say('moving: 0.9 s on the widget, moving about within it, never 0.1 s at one place', await page.evaluate(() => tips()));
  await wait(700);
  say('moving: 0.7 s after it stopped there', await page.evaluate(() => tips()));
  for (let i = 1; i <= 4; i++) { await page.mouse.move(360 + 10 * i, 335); await wait(60); }
  say('moving: the tip showing, the pointer moved again within the widget', await page.evaluate(() => tips()));
  await page.close();

  // ---- a finger ----
  page = await bootedPage(browser, errors);
  await page.touchscreen.tap(ON.x, ON.y);
  await wait(150);
  say('finger: 150 ms after a tap on the widget', await page.evaluate(() => tips()));
  await wait(1000);
  say('finger: 1.15 s after the tap, the finger long gone', await page.evaluate(() => tips()));
  say('finger: the pointer kind the hand saw', await page.evaluate(() => String(world.hand.pointerType)));
  await page.close();

  // ---- a carrier inside a carrier (a mouse) ----
  page = await bootedPage(browser, errors);
  await page.evaluate(() => {
    S.outer = new RectangleWdgt(new Point(320, 200), Color.create(200, 160, 120));
    S.outer.toolTipMessage = 'the outer one';
    S.outer.moveTo(new Point(700, 420));
    world.add(S.outer);
    S.inner = new RectangleWdgt(new Point(100, 60), Color.create(160, 200, 120));
    S.inner.toolTipMessage = 'the inner one';
    S.outer.add(S.inner);
    S.inner.moveTo(new Point(860, 500));
  });
  await wait(300);
  await page.mouse.move(BARE.x - 500, BARE.y);
  await page.mouse.move(910, 530, { steps: 8 });
  await wait(1000);
  say('nested: 1 s after coming onto the inner carrier', await page.evaluate(() => tips()));
  await page.mouse.move(740, 450, { steps: 8 });
  await wait(1000);
  say('nested: 1 s after walking off the inner one, still on the outer', await page.evaluate(() => tips()));
  await page.close();

  console.log('page errors: ' + errors.length + (errors.length ? '\n  ' + errors.join('\n  ') : ''));
  await browser.close();
  process.exit(0);
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(0); });
