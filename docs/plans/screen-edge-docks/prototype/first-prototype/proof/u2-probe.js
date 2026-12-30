'use strict';
// WHAT UNIT 2 DOES, MEASURED on the proving clone's own build (no plant: the product as the unit leaves it). Each
// scenario runs on a fresh page of index.html by real pointer gestures, prints what it measured as one JSON line,
// and writes its pictures under proof/look/.
//   SCREEN_DOCKS_BUILD=<clone>/Fizzygum-builds/latest node u2-probe.js [--only=name,name]
const L = require('../lib.js');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const only = arg('only', '').split(',').filter(Boolean);
const tag = arg('tag', 'u2');
const out = (name) => L.path.join(__dirname, 'look', tag + '-' + name + '.png');
const DWELL = 900;

const scene = (page, o) => page.evaluate((o) => {
  const toolbox = (new PaintToolbarWdgt).inAWindowOfMyOwn();
  window.TB = world.openFrameHuggingPayload(toolbox, new Point(330, 150));
  window.SLIDES = world.openFrameWith(new SlideWdgt, new Point(520, 400), new Point(o.slidesX || 560, 160));
  if (o.textBar) { const bar = (new TextToolbarWdgt).inAWindowOfMyOwn(); window.TXT = world.openFrameHuggingPayload(bar, new Point(480, 600)); }
  if (o.docs) window.DOCS = world.openFrameWith(new DocumentWdgt, new Point(300, 360), new Point(900, 220));
  return true;
}, o || {});
const stripOf = (page, name) => page.evaluate((n) => { const b = window[n].bar.bounds; return [Math.round(b.left() + Math.min(14, b.width() / 4)), Math.round(b.top() + b.height() / 2)]; }, name);
const box = 'const bx = (w) => w ? "[" + w.left() + "@" + w.top() + " | " + w.width() + "@" + w.height() + "]" : null;';
const state = (page, name) => page.evaluate(new Function('n', box + `
  const f = window[n];
  return { parent: f.parent && f.parent.constructor.name, spec: f.layoutSpec ? f.layoutSpec.constructor.name + (f.layoutSpec.side ? ':' + f.layoutSpec.side + '#' + f.layoutSpec.rank : '') : null,
    bounds: bx(f), internal: f.isInternal(), topLevel: f.isTopLevelWindow(), close: !!f.closeButton, resizer: !!(f.resizer && f.resizer.isVisible),
    host: f.contents && f.contents.hostWindow ? String(f.contents.hostWindow() && f.contents.hostWindow().constructor.name) : 'n/a' };`), name);
// what stands on the desktop: the work area, each icon, the clock, the bin opener, the undo steps the desktop keeps
const desk = (page) => page.evaluate(new Function(box + `
  const icons = world.children.filter((c) => c.isDesktopIcon && c.isDesktopIcon() && c.isFreeFloating()).map((c) => c.left() + '@' + c.top());
  const clock = world.children.find((c) => /Clock/.test(c.constructor.name));
  const bin = world.children.find((c) => /BinOpener/.test(c.constructor.name));
  const a = world.workArea();
  return { area: '[' + a.left() + '@' + a.top() + ' | ' + a.width() + '@' + a.height() + ']', icons: icons.join(' '), clock: bx(clock), bin: bx(bin),
    steps: (world._history && world._history.undoSteps ? world._history.undoSteps.length : 0), canUndo: !!(world.canUndo && world.canUndo()),
    focused: (world.focusedFrame && world.focusedFrame()) ? world.focusedFrame().constructor.name : String(world._deriveFocusedFrame && world._deriveFocusedFrame() && world._deriveFocusedFrame().colloquialName()) };`));
const edge = (page, side) => { const vp = page.viewport(); return { left: [16, 400], right: [vp.width - 16, 400], top: [640, 12], bottom: [640, vp.height - 12] }[side]; };
async function dockByHand(page, name, side, shotName) {
  const from = await stripOf(page, name), to = edge(page, side);
  await L.drag(page, from, to, { dwell: DWELL, beforeRelease: async () => { await page.mouse.move(to[0], to[1] + 1); await L.frames(page, 3); if (shotName) await L.shot(page, out(shotName)); } });
  await L.frames(page, 8);
}
const fresh = async (browser, o) => { const r = await L.protoPage(browser, o || {}); return r; };

const SCENARIOS = {
  // a toolbox docked at the left screen edge by hand, then lifted out again by its strip: what moved, and back
  async leftRoom(browser) {
    const { page, errors } = await fresh(browser);
    await scene(page);
    await L.frames(page, 6);
    const before = { desk: await desk(page), slides: (await state(page, 'SLIDES')).bounds, tb: await state(page, 'TB') };
    await L.shot(page, out('a0-before'));
    await dockByHand(page, 'TB', 'left', 'a1-held-at-the-edge');
    await L.shot(page, out('a2-docked'));
    const docked = { desk: await desk(page), slides: (await state(page, 'SLIDES')).bounds, tb: await state(page, 'TB') };
    const from = await stripOf(page, 'TB');
    await L.drag(page, from, [520, 380], {});
    await L.frames(page, 8);
    await L.shot(page, out('a3-lifted-out'));
    const after = { desk: await desk(page), slides: (await state(page, 'SLIDES')).bounds, tb: await state(page, 'TB') };
    return { before, docked, after, backExactly: before.desk.icons === after.desk.icons && before.slides === after.slides && before.desk.clock === after.desk.clock && before.desk.area === after.desk.area, errors };
  },
  // two bands: a text bar across the top, the toolbox down the left; then to the right and the bottom by their rows
  async twoBands(browser) {
    const { page, errors } = await fresh(browser);
    await scene(page, { textBar: true });
    const before = await desk(page);
    await dockByHand(page, 'TB', 'left');
    await dockByHand(page, 'TXT', 'top', 'b0-text-bar-held-at-the-top');
    await L.shot(page, out('b1-two-bands'));
    const two = { tb: await state(page, 'TB'), txt: await state(page, 'TXT'), desk: await desk(page) };
    const offered = await page.evaluate(() => TB.dockHost().edgeDocks().letsLeave(TB));
    await page.evaluate(() => { TB.dockAtSide(undefined, undefined, 'right'); TXT.dockAtSide(undefined, undefined, 'bottom'); }); await L.frames(page, 8);
    await L.shot(page, out('b2-right-and-bottom'));
    const other = { tb: await state(page, 'TB'), txt: await state(page, 'TXT'), desk: await desk(page) };
    await page.evaluate(() => { TB.floatOutOfDock(); }); await L.frames(page, 8);
    await page.evaluate(() => { TXT.floatOutOfDock(); }); await L.frames(page, 8);
    await L.shot(page, out('b3-floated'));
    const floated = { tb: await state(page, 'TB'), txt: await state(page, 'TXT'), desk: await desk(page) };
    return { before, two, offered, other, floated, iconsBack: before.icons === floated.desk.icons, errors };
  },
  // the browser's window made smaller, then as it was
  async resize(browser) {
    const { page, errors } = await fresh(browser);
    await scene(page, { textBar: true });
    await dockByHand(page, 'TB', 'left');
    await dockByHand(page, 'TXT', 'top');
    const at1280 = { tb: (await state(page, 'TB')).bounds, txt: (await state(page, 'TXT')).bounds, slides: (await state(page, 'SLIDES')).bounds, desk: await desk(page) };
    await page.setViewport({ width: 1000, height: 600, deviceScaleFactor: 1 });
    await L.sleep(600); await L.frames(page, 8);
    await L.shot(page, out('c0-browser-smaller'));
    const small = { tb: (await state(page, 'TB')).bounds, txt: (await state(page, 'TXT')).bounds, slides: (await state(page, 'SLIDES')).bounds, desk: await desk(page) };
    await page.setViewport({ width: 1280, height: 760, deviceScaleFactor: 1 });
    await L.sleep(600); await L.frames(page, 8);
    const back = { tb: (await state(page, 'TB')).bounds, txt: (await state(page, 'TXT')).bounds, slides: (await state(page, 'SLIDES')).bounds, desk: await desk(page) };
    return { at1280, small, back, same: JSON.stringify(at1280) === JSON.stringify(back), errors };
  },
  // any window: a document docked at the right edge; a window flush at the left edge and one hanging off it
  async anyWindow(browser) {
    const { page, errors } = await fresh(browser);
    await scene(page, { docs: true });
    await page.evaluate(() => {
      window.FLUSH = world.openFrameWith(new PanelWdgt, new Point(200, 120), new Point(0, 560));
      window.OFF = world.openFrameWith(new PanelWdgt, new Point(200, 100), new Point(-60, 420));
    });
    await L.frames(page, 8);
    const before = { flush: (await state(page, 'FLUSH')).bounds, off: (await state(page, 'OFF')).bounds, slides: (await state(page, 'SLIDES')).bounds, desk: await desk(page) };
    await dockByHand(page, 'DOCS', 'right', 'd0-a-document-held-at-the-right');
    await L.shot(page, out('d1-a-document-docked'));
    const docsDocked = { docs: await state(page, 'DOCS'), slides: (await state(page, 'SLIDES')).bounds, desk: await desk(page) };
    await dockByHand(page, 'TB', 'left');
    await L.shot(page, out('d2-and-a-toolbox-left'));
    const both = { flush: (await state(page, 'FLUSH')).bounds, off: (await state(page, 'OFF')).bounds, slides: (await state(page, 'SLIDES')).bounds, desk: await desk(page) };
    await page.evaluate(() => { TB.floatOutOfDock(); }); await L.frames(page, 8);
    await page.evaluate(() => { DOCS.floatOutOfDock(); }); await L.frames(page, 8);
    await L.shot(page, out('d3-both-floated'));
    const after = { flush: (await state(page, 'FLUSH')).bounds, off: (await state(page, 'OFF')).bounds, slides: (await state(page, 'SLIDES')).bounds, desk: await desk(page), docs: await state(page, 'DOCS'), tb: await state(page, 'TB') };
    return { before, docsDocked, both, after, backExactly: before.flush === after.flush && before.off === after.off && before.slides === after.slides && before.desk.icons === after.desk.icons, errors };
  },
  // a desktop with a band, saved and loaded
  async saveLoad(browser) {
    const { page, errors } = await fresh(browser);
    await scene(page, { textBar: true });
    await dockByHand(page, 'TB', 'left');
    await dockByHand(page, 'TXT', 'top');
    const saved = { desk: await desk(page), tb: (await state(page, 'TB')).bounds, txt: (await state(page, 'TXT')).bounds, slides: (await state(page, 'SLIDES')).bounds };
    const loaded = await page.evaluate(new Function(box + `
      const file = world.serializeWorldSnapshot();
      world.loadWorldSnapshot(file, { skipConfirm: true });
      const docks = world.edgeDocks();
      const left = docks.framesAt('left')[0], top = docks.framesAt('top')[0];
      const slides = world.children.find((c) => c.contents && /Slide/.test(c.contents.constructor.name));
      window.TB = left; window.TXT = top; window.SLIDES = slides;
      return { bytes: file.length, left: left && left.contents.constructor.name, top: top && top.contents.constructor.name };`));
    await L.frames(page, 10);
    await L.shot(page, out('e0-loaded'));
    const after = { desk: await desk(page), tb: (await state(page, 'TB')).bounds, txt: (await state(page, 'TXT')).bounds, slides: (await state(page, 'SLIDES')).bounds };
    return { saved, loaded, after, same: JSON.stringify(saved) === JSON.stringify(after), tbState: await state(page, 'TB'), errors };
  },
  // a docked toolbox works for the person: its pencil draws on a slide's page and on the desktop
  async paints(browser) {
    const { page, errors } = await fresh(browser);
    await scene(page);
    await dockByHand(page, 'TB', 'left');
    const pencil = await page.evaluate(() => { let found; TB.forAllChildrenBottomToTop((w) => { if (!found && w.glassBoxItem && w.glassBoxItem() && w.glassBoxItem().drawingChoice === 'PencilMarkWdgt') found = w; }); if (!found) return null; const b = found.bounds; return { at: [Math.round(b.left() + b.width() / 2), Math.round(b.top() + b.height() / 2)] }; });
    if (!pencil) return { failed: 'no pencil cell found', errors };
    await page.mouse.click(pencil.at[0], pencil.at[1]); await L.frames(page, 6);
    const held = await page.evaluate(() => ({ person: world.user.armedDrawingTool, host: String(TB.contents.hostWindow()) }));
    const pageBox = await page.evaluate(() => { const b = SLIDES.workpiece().bounds; return [b.left(), b.top(), b.width(), b.height()]; });
    const a = [pageBox[0] + 60, pageBox[1] + 60], b = [pageBox[0] + 260, pageBox[1] + 170];
    await L.drag(page, a, b, { steps: 16 });
    await L.drag(page, [430, 660], [660, 700], { steps: 16 });
    await L.frames(page, 8);
    await L.shot(page, out('f0-paints'));
    const marks = await page.evaluate(() => ({ onPage: SLIDES.workpiece().children.filter((c) => /Mark/.test(c.constructor.name)).length, onDesktop: world.children.filter((c) => /Mark/.test(c.constructor.name)).length }));
    return { pencil, held, marks, errors };
  },
  // whose edge: a frame held over a window's own left edge docks on the window; held at the screen's edge over a
  // window lying there, on the desktop
  async whoseEdge(browser) {
    const { page, errors } = await fresh(browser);
    await scene(page, { slidesX: 20 });
    await L.frames(page, 6);
    const slides = await page.evaluate(() => [SLIDES.left(), SLIDES.top(), SLIDES.width(), SLIDES.height()]);
    // the window's own left edge strip, 60 px in from the screen's edge: past the desktop's 50 px strip
    const from = await stripOf(page, 'TB');
    const onWindowEdge = [slides[0] + 60, slides[1] + 220];
    const asked = await page.evaluate((p) => ({ window: SLIDES.edgeDocks().sideOfferedAt(new Point(p[0], p[1])), desktop: world.edgeDocks().sideOfferedAt(new Point(p[0], p[1])) }), onWindowEdge);
    return { slides, asked, errors };
  },
};

(async () => {
  const names = only.length ? only : Object.keys(SCENARIOS);
  for (const name of names) {
    const browser = await L.launch();
    try { console.log(name, JSON.stringify(await SCENARIOS[name](browser))); }
    catch (e) { console.log(name, 'THREW', String(e && e.stack || e).slice(0, 900)); }
    await browser.close();
  }
})();
