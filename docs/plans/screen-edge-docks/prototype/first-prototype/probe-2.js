'use strict';
// THE SCENARIOS of the screen-docks prototype, each on a fresh page: what it prints is what was measured, and each
// writes pictures under out/. No source change: the plant alone (screen-dock-plant.js).
//   node probe-2.js [--only=name,name]
const L = require('./lib.js');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const only = arg('only', '').split(',').filter(Boolean);
const out = (name) => L.path.join(__dirname, 'out', name + '.png');
const DWELL = 900;

const scene = (page, o) => page.evaluate((o) => {
  const toolbox = (new PaintToolbarWdgt).inAWindowOfMyOwn();
  window.TB = world.openFrameHuggingPayload(toolbox, new Point(330, 150));
  window.SLIDES = world.openFrameWith(new SlideWdgt, new Point(520, 400), new Point(o.slidesX || 560, 160));
  if (o.textBar) { const bar = (new TextToolbarWdgt).inAWindowOfMyOwn(); window.TXT = world.openFrameHuggingPayload(bar, new Point(480, 600)); }
  return true;
}, o || {});
const stripOf = (page, name) => page.evaluate((n) => { const b = window[n].bar.bounds; return [Math.round(b.left() + Math.min(14, b.width() / 4)), Math.round(b.top() + b.height() / 2)]; }, name);
const state = (page, name) => page.evaluate((n) => { const f = window[n]; return { parent: f.parent && f.parent.constructor.name, spec: f.layoutSpec ? f.layoutSpec.constructor.name + (f.layoutSpec.side ? ':' + f.layoutSpec.side : '') : 'none', bounds: f.bounds.toString(), look: f._frameLook().manifestation, lists: world.dockedFrames ? Object.fromEntries(Object.entries(world.dockedFrames).map(([k, v]) => [k, v.length])) : undefined }; }, name);
const edge = (page, side) => { const vp = page.viewport(); return { left: [16, 400], right: [vp.width - 16, 400], top: [640, 12], bottom: [640, vp.height - 12] }[side]; };
async function dockByHand(page, name, side, shotName) {
  const from = await stripOf(page, name), to = edge(page, side);
  await L.drag(page, from, to, { dwell: DWELL, beforeRelease: async () => { await page.mouse.move(to[0], to[1] + 1); await L.frames(page, 3); if (shotName) await L.shot(page, out(shotName)); } });
  await L.frames(page, 8);
}

const SCENARIOS = {
  // today: no plant. A toolbox dragged to the left screen edge and held there
  async today(browser) {
    const { page, errors } = await L.protoPage(browser, {});
    await scene(page);
    await L.frames(page, 6);
    await L.shot(page, out('s0-scene'));
    await dockByHand(page, 'TB', 'left', 's1-today-held-at-the-edge');
    await L.shot(page, out('s1-today-released'));
    return { state: await state(page, 'TB'), errors };
  },
  async leftOver(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'none' } });
    await scene(page);
    await dockByHand(page, 'TB', 'left', 's2-held-at-the-edge');
    await L.shot(page, out('s2-docked-over'));
    return { state: await state(page, 'TB'), errors };
  },
  async leftRoom(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await scene(page);
    await dockByHand(page, 'TB', 'left');
    await L.shot(page, out('s3-docked-room'));
    return { state: await state(page, 'TB'), slides: (await state(page, 'SLIDES')).bounds, errors };
  },
  // two bands: a text bar across the top, the toolbox down the left; then the way out by the strip
  async twoBandsAndOut(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await scene(page, { textBar: true });
    await dockByHand(page, 'TB', 'left');
    await dockByHand(page, 'TXT', 'top', 's4-text-bar-held-at-the-top');
    await L.shot(page, out('s4-two-bands'));
    const two = { tb: await state(page, 'TB'), txt: await state(page, 'TXT') };
    // out again: the toolbox by its strip, to the middle of the desktop
    const from = await stripOf(page, 'TB');
    await L.drag(page, from, [520, 380], {});
    await L.frames(page, 8);
    await L.shot(page, out('s5-toolbox-lifted-out'));
    return { two, afterLift: { tb: await state(page, 'TB'), txt: await state(page, 'TXT'), slides: (await state(page, 'SLIDES')).bounds }, errors };
  },
  // the other two edges
  async rightAndBottom(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await scene(page, { textBar: true });
    await dockByHand(page, 'TB', 'right');
    await dockByHand(page, 'TXT', 'bottom');
    await L.shot(page, out('s6-right-and-bottom'));
    return { tb: await state(page, 'TB'), txt: await state(page, 'TXT'), errors };
  },
  // flush against the screen's edge
  async flush(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 0, room: 'makeRoom' } });
    await scene(page, { textBar: true });
    await dockByHand(page, 'TB', 'left');
    await dockByHand(page, 'TXT', 'top');
    await L.shot(page, out('s7-flush'));
    return { tb: await state(page, 'TB'), txt: await state(page, 'TXT'), errors };
  },
  // a docked toolbox works for the person: its pencil draws on a slide's page and on the desktop
  async paints(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await scene(page);
    await dockByHand(page, 'TB', 'left');
    const pencil = await page.evaluate(() => { let found; TB.forAllChildrenBottomToTop((w) => { if (!found && w.toolTipMessage && /pencil/i.test(String(w.toolTipMessage))) found = w; }); if (!found) return null; const b = found.bounds; return { at: [Math.round(b.left() + b.width() / 2), Math.round(b.top() + b.height() / 2)], tip: String(found.toolTipMessage).split('\n')[0], host: String(ToolbarWdgt.hostWindowOf(found)) }; });
    if (!pencil) return { failed: 'no pencil cell found', errors };
    await page.mouse.click(pencil.at[0], pencil.at[1]); await L.frames(page, 6);
    const pageBox = await page.evaluate(() => { const b = SLIDES.workpiece().bounds; return [b.left(), b.top(), b.width(), b.height()]; });
    const a = [pageBox[0] + 60, pageBox[1] + 60], b = [pageBox[0] + 260, pageBox[1] + 170];
    await L.drag(page, a, b, { steps: 16 });
    await L.drag(page, [330, 660], [560, 700], { steps: 16 });
    await L.frames(page, 8);
    await L.shot(page, out('s8-paints'));
    const marks = await page.evaluate(() => ({ onPage: SLIDES.workpiece().children.filter((c) => /Mark/.test(c.constructor.name)).length, onDesktop: world.children.filter((c) => /Mark/.test(c.constructor.name)).length }));
    return { pencil, marks, errors };
  },
  // the browser's window is made smaller, then larger
  async resize(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await scene(page, { textBar: true });
    await dockByHand(page, 'TB', 'left');
    await dockByHand(page, 'TXT', 'top');
    await page.setViewport({ width: 1000, height: 600, deviceScaleFactor: 1 });
    await L.sleep(600); await L.frames(page, 8);
    await L.shot(page, out('s9-browser-smaller'));
    const small = { tb: await state(page, 'TB'), txt: await state(page, 'TXT') };
    await page.setViewport({ width: 1280, height: 760, deviceScaleFactor: 1 });
    await L.sleep(600); await L.frames(page, 8);
    return { small, back: { tb: await state(page, 'TB'), txt: await state(page, 'TXT') }, errors };
  },
  // the band's own rows: "Dock > Right", then "Float"
  async rows(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await scene(page);
    await dockByHand(page, 'TB', 'left');
    const offered = await page.evaluate(() => !!(TB._myEdgeDockSpec() && TB.parent.wantsDetachOfChild(TB)));
    await page.evaluate(() => TB.dockAtSide(undefined, undefined, 'right')); await L.frames(page, 8);
    const resided = await state(page, 'TB');
    await L.shot(page, out('s10-resided-right'));
    await page.evaluate(() => TB.floatOutOfDock()); await L.frames(page, 8);
    await L.shot(page, out('s10-floated'));
    return { offered, resided, floated: await state(page, 'TB'), errors };
  },
};

(async () => {
  const names = only.length ? only : Object.keys(SCENARIOS);
  for (const name of names) {
    const browser = await L.launch();
    try { console.log(name, JSON.stringify(await SCENARIOS[name](browser))); }
    catch (e) { console.log(name, 'THREW', String(e && e.stack || e).slice(0, 700)); }
    await browser.close();
  }
})();
