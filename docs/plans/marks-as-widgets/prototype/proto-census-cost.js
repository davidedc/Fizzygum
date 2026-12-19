'use strict';
// THE CENSUS of the surface rule (what a primary press with a tool in hand would do at every point of a busy
// desktop) and THE COST of a stroke hosted by the hand (world cycle times during a stroke, beside the build's own).
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 900 node .scratch/marks-as-widgets/proto-census-cost.js census sw@1
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 900 node .scratch/marks-as-widgets/proto-census-cost.js cost sw@2 native@2
const { path, fs, launch, protoPage, frames, shot } = require('./proto-lib.js');
const OUT = path.join(__dirname, 'out');
fs.mkdirSync(OUT, { recursive: true });
const mode = process.argv[2];
const tags = process.argv.slice(3);

async function census(browser, tag) {
  const { page, errors } = await protoPage(browser, tag, { width: 1920, height: 1040 });
  await page.evaluate(async () => {
    await world.parts.ensureAllLoaded(['authoring', 'spreadsheet', 'meta-tools']);
    const P = (x, y) => new Point(x, y);
    const at = (col, row) => P(190 + col * 430, 20 + row * 500);
    const open = (content, col, row) => world.openFrameWith(content, P(420, 480), at(col, row));
    window.census = {};
    census.docs = open(new DocumentWdgt, 0, 0);
    census.sheets = open(new SpreadsheetWdgt, 1, 0);
    census.slides = open(new SlideWdgt, 2, 0);
    census.dash = open(new DashboardWdgt, 3, 0);
    census.draw = ImageWdgt.openInWindowAt(at(0, 1)); census.draw.setExtent(P(420, 480));
    census.panel = open(new GenericPanelWdgt, 1, 1);
    census.patch = open(new PatchProgrammingWdgt, 2, 1);
    census.toolbar = world.openFrameHuggingPayload(new SuperToolbarWdgt, at(3, 1));
    const find = (root, klass) => (function f(w) { if (w instanceof klass) return w; for (const c of w.children) { const r = f(c); if (r) return r; } })(root);
    // content on the slide: a rectangle, a text, a slider, a button, and a window nested in it
    const slidePage = find(census.slides, StretchablePanelWdgt);
    const put = (w, x, y, wd, ht) => { slidePage.add(w); w.setBounds(new Rectangle(slidePage.left() + x, slidePage.top() + y, slidePage.left() + x + wd, slidePage.top() + y + ht)); return w; };
    put(new RectangleWdgt(P(80, 50), Color.create(90, 130, 220)), 10, 10, 80, 50);
    put(new TextWdgt('some text on the slide'), 110, 10, 150, 40);
    put(new SliderWdgt, 10, 80, 20, 120);
    // loose things on the desktop: a rectangle, a text, a bare panel
    const loose = (w, x, y, wd, ht) => { world.add(w); w.setBounds(new Rectangle(x, y, x + wd, y + ht)); return w; };
    loose(new RectangleWdgt(P(80, 50), Color.create(220, 130, 90)), 20, 700, 120, 70);
    loose(new TextWdgt('a text on the desktop'), 20, 790, 150, 40);
    loose(new PanelWdgt, 20, 850, 150, 100);
  });
  await frames(page, 8);
  // a context menu on the desktop, open
  await page.mouse.click(1890, 600, { button: 'right' });
  await frames(page, 6);
  const rows = await page.evaluate(() => Proto.census(6));
  await shot(page, path.join(OUT, `census-${tag}.png`));
  const lines = rows.map((r) => String(r.count).padStart(6) + '  ' + r.key + '   @' + r.at.join(','));
  fs.writeFileSync(path.join(OUT, `census-${tag}.txt`), lines.join('\n') + '\n');
  // the summary: by verdict, the classes pressed
  const byVerdict = new Map();
  for (const r of rows) {
    const [chain, verdict] = r.key.split('  =>  ');
    const pressed = chain.split(' < ')[0];
    const key = verdict;
    const entry = byVerdict.get(key) || { count: 0, pressed: new Map() };
    entry.count += r.count; entry.pressed.set(pressed, (entry.pressed.get(pressed) || 0) + r.count);
    byVerdict.set(key, entry);
  }
  console.log('== census ' + tag + '  (' + rows.length + ' distinct paths, written to out/census-' + tag + '.txt)');
  for (const [verdict, entry] of Array.from(byVerdict).sort((a, b) => b[1].count - a[1].count)) {
    console.log(String(entry.count).padStart(7) + '  ' + verdict);
    console.log('           pressed: ' + Array.from(entry.pressed).sort((a, b) => b[1] - a[1]).map(([k, v]) => k + ' ' + v).join(', ').slice(0, 700));
  }
  console.log('console errors: ' + errors.length); for (const e of errors.slice(0, 5)) console.log('  ' + e);
  await page.close();
}

async function cost(browser, tag) {
  const { page, errors } = await protoPage(browser, tag, { width: 1920, height: 880 });
  await page.evaluate(() => {
    const cycle = world.doOneCycle;
    world.doOneCycle = function () { const t = performance.now(); const r = cycle.apply(this, arguments); if (Proto.cycleTimes) Proto.cycleTimes.push(performance.now() - t); return r; };
  });
  const zigzag = (origin, wide, tall, moves) => { const pts = []; for (let i = 0; i <= moves; i++) pts.push([origin[0] + Math.round(wide * i / moves), origin[1] + ((i % 2) ? tall : 0) + Math.round(8 * Math.sin(i))]); return pts; };
  const timedStroke = async (pts) => {
    await page.mouse.move(pts[0][0], pts[0][1]); await frames(page, 2);
    await page.mouse.down(); await frames(page, 2);
    await page.evaluate(() => { Proto.cycleTimes = []; });
    for (const [x, y] of pts.slice(1)) { await page.mouse.move(x, y); await frames(page, 1); }
    const times = await page.evaluate(() => { const t = Proto.cycleTimes; Proto.cycleTimes = undefined; return t; });
    await page.mouse.up(); await frames(page, 3);
    const sorted = times.slice().sort((a, b) => a - b);
    const q = (p) => sorted[Math.min(sorted.length - 1, Math.floor(p * sorted.length))];
    return { cycles: times.length, median: +q(0.5).toFixed(1), p90: +q(0.9).toFixed(1), max: +sorted[sorted.length - 1].toFixed(1) };
  };
  const boxOf = (expr) => page.evaluate((expr) => { const w = eval(expr); const tl = w.localPointToScreen(w.position()); return [tl.x, tl.y, w.width(), w.height()]; }, expr);
  const results = {};
  // (a) the build's own path, a Draw window's drawing as it opens
  await page.evaluate(() => { Proto.enabled = false; window.draw = ImageWdgt.openInWindowAt(new Point(200, 40)); });
  await frames(page, 5);
  let box = await boxOf('window.draw.workpiece()');
  results['built: pencil on a Draw window (' + box[2] + 'x' + box[3] + ')'] = await timedStroke(zigzag([box[0] + 20, box[1] + 40], box[2] - 40, 200, 60));
  // (b) the prototype on the same drawing
  await page.evaluate(() => { Proto.enabled = true; });
  results['proto: pencil on the same drawing'] = await timedStroke(zigzag([box[0] + 20, box[1] + 100], box[2] - 40, 200, 60));
  // (c) the build's own path on a drawing the size of the screen
  await page.evaluate(() => { Proto.enabled = false; window.draw.fullDestroy(); const canvas = new StretchableCanvasWdgt; window.big = new StretchableWidgetContainerWdgt(canvas); window.bigCanvas = canvas; world.add(window.big); window.big.setBounds(new Rectangle(10, 10, 1910, 870)); world.user.holdDrawingChoice('tool', 'PencilTool'); });
  await frames(page, 5);
  box = await boxOf('window.bigCanvas');
  results['built: pencil on a drawing the size of the screen (' + box[2] + 'x' + box[3] + ')'] = await timedStroke(zigzag([box[0] + 100, box[1] + 100], 1500, 500, 60));
  await page.evaluate(() => { Proto.enabled = true; });
  results['proto: pencil on the same screen-sized drawing'] = await timedStroke(zigzag([box[0] + 100, box[1] + 200], 1500, 500, 60));
  // (d) the prototype on the bare desktop: the sheet is the size of the world
  await page.evaluate(() => { window.big.fullDestroy(); });
  await frames(page, 5);
  results['proto: pencil on the bare desktop (sheet 1920x880)'] = await timedStroke(zigzag([300, 150], 1400, 500, 60));
  await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'ToothpasteTool'); });
  results['proto: toothpaste on the bare desktop'] = await timedStroke(zigzag([300, 250], 1400, 500, 60));
  // (e) the prototype on a slide
  await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'PencilTool'); window.slides = world.openFrameWith(new SlideWdgt, new Point(640, 520), new Point(40, 40)); window.slidePage = (function find(w) { if (w instanceof StretchablePanelWdgt) return w; for (const c of w.children) { const f = find(c); if (f) return f; } })(window.slides); });
  await frames(page, 5);
  box = await boxOf('window.slidePage');
  results['proto: pencil on a slide (' + box[2] + 'x' + box[3] + ')'] = await timedStroke(zigzag([box[0] + 20, box[1] + 40], box[2] - 40, 200, 60));
  // (f) idle cycles, for scale
  await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); Proto.cycleTimes = []; });
  await frames(page, 40);
  const idle = await page.evaluate(() => { const t = Proto.cycleTimes.slice().sort((a, b) => a - b); Proto.cycleTimes = undefined; return { cycles: t.length, median: +t[Math.floor(t.length / 2)].toFixed(1), max: +t[t.length - 1].toFixed(1) }; });
  results['idle cycles'] = idle;
  console.log('== cost ' + tag + '   (world cycle, ms)');
  for (const [k, v] of Object.entries(results)) console.log('   ' + k.padEnd(66) + JSON.stringify(v));
  console.log('   console errors: ' + errors.length); for (const e of errors.slice(0, 5)) console.log('     ' + e);
  fs.writeFileSync(path.join(OUT, `cost-${tag}.json`), JSON.stringify(results, null, 1));
  await page.close();
}

(async () => {
  const browser = await launch();
  try { for (const tag of tags) await (mode === 'census' ? census : cost)(browser, tag); } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
