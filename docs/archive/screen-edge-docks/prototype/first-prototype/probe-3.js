'use strict';
// MORE SCENARIOS: an ordinary window docked at a screen edge; what Undo does after a dock (today on a window, and on
// the prototype at the screen edge); who stands in front when a window is dragged over a band.
//   node probe-3.js [--only=name,name]
const L = require('./lib.js');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const only = arg('only', '').split(',').filter(Boolean);
const out = (name) => L.path.join(__dirname, 'out', name + '.png');
const DWELL = 900;
const stripOf = (page, name) => page.evaluate((n) => { const b = window[n].bar.bounds; return [Math.round(b.left() + Math.min(14, b.width() / 4)), Math.round(b.top() + b.height() / 2)]; }, name);
const titleOf = (page, name) => page.evaluate((n) => { const b = window[n].bar.bounds; return [Math.round(b.left() + b.width() / 2), Math.round(b.top() + b.height() / 2)]; }, name);
const state = (page, name) => page.evaluate((n) => { const f = window[n]; return { parent: f.parent && f.parent.constructor.name, spec: f.layoutSpec ? f.layoutSpec.constructor.name + (f.layoutSpec.side ? ':' + f.layoutSpec.side : '') : 'none', bounds: f.bounds.toString(), look: f._frameLook().manifestation }; }, name);
const edge = (page, side) => { const vp = page.viewport(); return { left: [16, 400], right: [vp.width - 16, 400], top: [640, 12], bottom: [640, vp.height - 12] }[side]; };
async function carry(page, from, to, shotName) {
  await L.drag(page, from, to, { dwell: DWELL, beforeRelease: async () => { await page.mouse.move(to[0], to[1] + 1); await L.frames(page, 3); if (shotName) await L.shot(page, out(shotName)); } });
  await L.frames(page, 8);
}
const undo = async (page) => { await page.keyboard.down('Meta'); await page.keyboard.press('z'); await page.keyboard.up('Meta'); await L.frames(page, 8); };

const SCENARIOS = {
  // an ordinary window (a Docs Maker) docked at the right screen edge
  async aDocument(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await page.evaluate(() => { window.DOCS = world.openFrameWith(new DocumentWdgt, new Point(360, 420), new Point(420, 160)); window.SLIDES = world.openFrameWith(new SlideWdgt, new Point(420, 340), new Point(820, 300)); });
    await L.frames(page, 6);
    await L.shot(page, out('t1-a-document-before'));
    await carry(page, await titleOf(page, 'DOCS'), edge(page, 'right'), 't1-a-document-held');
    await L.shot(page, out('t1-a-document-docked'));
    return { docs: await state(page, 'DOCS'), slides: await state(page, 'SLIDES'), errors };
  },
  // TODAY: a toolbox docked on a Slides window by hand, then Cmd+Z
  async undoTodayOnAWindow(browser) {
    const { page, errors } = await L.protoPage(browser, {});
    await page.evaluate(() => { window.TB = world.openFrameHuggingPayload((new PaintToolbarWdgt).inAWindowOfMyOwn(), new Point(120, 150)); window.SLIDES = world.openFrameWith(new SlideWdgt, new Point(620, 460), new Point(420, 140)); });
    await L.frames(page, 6);
    const target = await page.evaluate(() => { const b = SLIDES.dockBandBoxAt('right'); return [Math.round(b.left() + b.width() / 2), Math.round(b.top() + b.height() / 2)]; });
    await carry(page, await stripOf(page, 'TB'), target);
    const docked = await state(page, 'TB');
    await page.mouse.click(60, 700); await L.frames(page, 4);
    const can = await page.evaluate(() => ({ subject: String(world.undoSubject && world.undoSubject()), canUndo: !!(world.undoSubject && world.undoSubject() && world.undoSubject().canUndo && world.undoSubject().canUndo()) }));
    await undo(page);
    return { docked, undoBefore: can, afterUndo: await state(page, 'TB'), errors };
  },
  // THE PROTOTYPE: a toolbox docked at the left screen edge, then Cmd+Z
  async undoAtTheScreenEdge(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await page.evaluate(() => { window.TB = world.openFrameHuggingPayload((new PaintToolbarWdgt).inAWindowOfMyOwn(), new Point(330, 150)); });
    await L.frames(page, 6);
    await carry(page, await stripOf(page, 'TB'), edge(page, 'left'));
    const docked = await state(page, 'TB');
    await page.mouse.click(700, 700); await L.frames(page, 4);
    const can = await page.evaluate(() => ({ subject: String(world.undoSubject && world.undoSubject()), canUndo: !!(world.undoSubject && world.undoSubject() && world.undoSubject().canUndo && world.undoSubject().canUndo()) }));
    await undo(page);
    await L.shot(page, out('t2-undo-at-the-screen-edge'));
    return { docked, undoBefore: can, afterUndo: await state(page, 'TB'), lists: await page.evaluate(() => Object.fromEntries(Object.entries(world.dockedFrames).map(([k, v]) => [k, v.length]))), errors };
  },
  // a window dragged over a band of the desktop, released, then the band pressed
  async inFront(browser) {
    const { page, errors } = await L.protoPage(browser, { proto: { inset: 'theme', room: 'makeRoom' } });
    await page.evaluate(() => { window.TB = world.openFrameHuggingPayload((new PaintToolbarWdgt).inAWindowOfMyOwn(), new Point(330, 150)); window.SLIDES = world.openFrameWith(new SlideWdgt, new Point(420, 340), new Point(520, 200)); });
    await L.frames(page, 6);
    await carry(page, await stripOf(page, 'TB'), edge(page, 'left'));
    const t = await titleOf(page, 'SLIDES');
    await L.drag(page, t, [t[0] - 560, t[1] + 40], {});
    await L.frames(page, 8);
    const order = () => page.evaluate(() => ({ band: world.children.indexOf(TB), slides: world.children.indexOf(SLIDES), slidesBounds: SLIDES.bounds.toString() }));
    const afterDrop = await order();
    await L.shot(page, out('t3-a-window-over-a-band'));
    await page.mouse.click(40, 600); await L.frames(page, 6);
    const afterPress = await order();
    await L.shot(page, out('t3-the-band-pressed'));
    return { afterDrop, afterPress, errors };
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
