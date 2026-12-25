'use strict';
// teleport-scenario.js — MEASURES where a scroll bar's button lands at a press on its track, the bar standing in three
// planes: the desktop's (identity), a turned island's (rotation), and a scrolled pane's (translation: a document inside
// a scrolled document). A press on a track asks the hand to drag the bar's button "far away to here"
// (SliderWdgt.pressBegan -> ActivePointerWdgt.nonFloatDragWdgtFarAwayToHere): the button's centre should come under the
// pointer. Printed per case: the press point in the bar's plane, the button's centre after the press (same plane), and
// how far apart they are along the bar's axis.
//
//   node teleport-scenario.js [--build=/abs/Fizzygum-builds/latest] [--shots=DIR]
//
// It reads; it changes nothing but the page it boots. Exit 0 always (a measurement, not a gate).
const path = require('path');
const fs = require('fs');
const TESTS_REPO = path.resolve(__dirname, '..', '..');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const arg = (name, fallback) => { const a = process.argv.find((x) => x.startsWith('--' + name + '=')); return a ? a.slice(name.length + 3) : fallback; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
const SHOTS = arg('shots', '');

const frames = (page, n) => page.evaluate((count) => new Promise((res) => { let k = 0; const f = () => { if (++k >= count) res(); else requestAnimationFrame(f); }; requestAnimationFrame(f); }), n);

(async () => {
  console.log('build: ' + BUILD);
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
  const page = await browser.newPage();
  const errors = [];
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await frames(page, 30);
  await page.mouse.move(5, 5);

  await page.evaluate(() => {
    const lorem = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Integer rhoncus pharetra nulla, vel maximus lectus posuere a. Phasellus finibus blandit ex vitae varius. Vestibulum blandit velit elementum, ornare ipsum sollicitudin, blandit nunc.';
    const doc = (x, y, w, h, paragraphs) => {
      const d = new DocumentViewportWdgt();
      world.add(d);
      d.moveTo(new Point(x, y));
      d.setExtent(new Point(w, h));
      for (let i = 0; i < paragraphs; i++) d.addNormalParagraph(lorem);
      return d;
    };
    window.S = {};
    S.upright = doc(40, 60, 300, 260, 8);
    S.turned = doc(480, 120, 300, 260, 8);
    S.turned.setRotationDegrees(30);
    // a document inside a scrolled document: the inner's plane is the outer's scrolled content's
    S.outer = doc(900, 60, 420, 420, 2);
    S.inner = new DocumentViewportWdgt();
    S.inner.setExtent(new Point(360, 200));
    S.outer.add(S.inner);
    for (let i = 0; i < 8; i++) S.inner.addNormalParagraph(lorem);
    for (let i = 0; i < 4; i++) S.outer.addNormalParagraph(lorem);
  });
  await frames(page, 6);

  // scroll the OUTER document by the wheel, the pointer over its first paragraph (outside the inner)
  const overOuter = await page.evaluate(() => { const b = S.outer.screenBounds(); return [Math.round(b.left() + 60), Math.round(b.top() + 30)]; });
  await page.mouse.move(overOuter[0], overOuter[1]);
  await frames(page, 3);
  await page.mouse.wheel({ deltaY: 90 });
  await frames(page, 6);

  const measure = async (name) => {
    // arrive on the bar first (a thin bar fattens under the pointer), then aim at 60% along the track as it then stands
    const arrive = await page.evaluate((n) => {
      const bar = S[n].vBar;
      const p = bar.localPointToScreen(new Point(Math.round(bar.left() + bar.width() / 2), Math.round(bar.top() + bar.height() * 0.6)));
      return [p.x, p.y];
    }, name);
    await page.mouse.move(arrive[0], arrive[1]);
    await frames(page, 6);
    const before = await page.evaluate((n) => {
      const d = S[n], bar = d.vBar;
      const inPlane = new Point(Math.round(bar.left() + bar.width() / 2), Math.round(bar.top() + bar.height() * 0.6));
      const p = bar.localPointToScreen(inPlane);
      return { aim: [p.x, p.y], mode: bar.indicatorMode, barPlane: [bar.left(), bar.top(), bar.width(), bar.height()],
        button: [bar.button.left(), bar.button.top(), bar.button.width(), bar.button.height()], value: bar.value };
    }, name);
    await page.mouse.move(before.aim[0], before.aim[1]);
    await frames(page, 3);
    await page.mouse.down();
    await frames(page, 4);
    const after = await page.evaluate((n, aim) => {
      const d = S[n], bar = d.vBar, hand = world.hand;
      const press = bar.screenPointToMyPlane(new Point(aim[0], aim[1]));
      const c = bar.button.center();
      const track = [bar.top() + bar.button.height() / 2, bar.bottom() - bar.button.height() / 2];
      return { dragsTheButton: hand.nonFloatDraggedWdgt === bar.button, pressInBarPlane: [+press.x.toFixed(2), +press.y.toFixed(2)],
        buttonCentre: [c.x, c.y], offAxis: +(c.y - press.y).toFixed(2), reachable: [track[0], track[1]], value: +bar.value.toFixed(3),
        island: d.parent instanceof TransformFrameWdgt };
    }, name, before.aim);
    if (SHOTS) { fs.mkdirSync(SHOTS, { recursive: true }); await page.screenshot({ path: path.join(SHOTS, 'track-press-' + name + '.png') }); }
    await page.mouse.up();
    await frames(page, 4);
    console.log(name.padEnd(8) + JSON.stringify({ before: { mode: before.mode, value: before.value, aim: before.aim.map((v) => +v.toFixed(2)) }, after }));
  };
  for (const n of ['upright', 'turned', 'inner']) await measure(n);
  const outerScroll = await page.evaluate(() => ({ outerValue: +S.outer.vBar.value.toFixed(3), innerInOuterTop: S.inner.top(), innerScreenTop: S.inner.screenBounds().top() }));
  console.log('nest:   ' + JSON.stringify(outerScroll));
  console.log('page errors: ' + errors.length + (errors.length ? '\n  ' + errors.slice(0, 5).join('\n  ') : ''));
  await browser.close();
})().catch((e) => { console.error('SCENARIO_ERROR ' + (e && e.stack || e)); process.exit(2); });
