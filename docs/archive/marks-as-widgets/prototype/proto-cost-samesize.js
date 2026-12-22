'use strict';
// THE SAME STROKE, THE SAME SIZE, ON A DRAWING AND ON THE DESKTOP: what a pointer move costs (the world cycle's
// time) on a Draw window's drawing as built, on the same drawing through the plan's design, and on the bare
// desktop with the sheet at the surface's box and with the sheet grown with the stroke (Proto.sheetGrows).
// Beside the cost, the mark each desktop stroke leaves is compared between the two sheets (its box, its pixels).
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 900 node .scratch/marks-as-widgets/proto-cost-samesize.js sw@2 native@2
const { path, fs, launch, protoPage, frames } = require('./proto-lib.js');
const OUT = path.join(__dirname, 'out');
fs.mkdirSync(OUT, { recursive: true });
const tags = process.argv.slice(2);

const zigzag = (origin, wide, tall, moves) => { const pts = []; for (let i = 0; i <= moves; i++) pts.push([origin[0] + Math.round(wide * i / moves), origin[1] + ((i % 2) ? tall : 0) + Math.round(8 * Math.sin(i))]); return pts; };
const diagonal = (origin, wide, tall, moves) => { const pts = []; for (let i = 0; i <= moves; i++) pts.push([origin[0] + Math.round(wide * i / moves), origin[1] + Math.round(tall * i / moves)]); return pts; };

async function run(browser, tag) {
  const { page, errors } = await protoPage(browser, tag, { width: 1920, height: 880 });
  await page.evaluate(() => {
    const cycle = world.doOneCycle;
    world.doOneCycle = function () { const t = performance.now(); const r = cycle.apply(this, arguments); if (Proto.cycleTimes) Proto.cycleTimes.push(performance.now() - t); return r; };
    Proto.feedbackAsWidget = true;
    Proto.straightOnDrawings = true;
  });
  // one stroke: the cycles that did a move's work (the busy ones), and what stayed
  const timedStroke = async (pts) => {
    await page.mouse.move(pts[0][0], pts[0][1]); await frames(page, 2);
    await page.mouse.down(); await frames(page, 2);
    await page.evaluate(() => { Proto.cycleTimes = []; Proto.sheetGrowths = 0; });
    for (const [x, y] of pts.slice(1)) { await page.mouse.move(x, y); await frames(page, 1); }
    const times = await page.evaluate(() => { const t = Proto.cycleTimes; Proto.cycleTimes = undefined; return t; });
    await page.mouse.up(); await frames(page, 3);
    // the moves' cycles are the costliest ones: one per move
    const busy = times.slice().sort((a, b) => b - a).slice(0, pts.length - 1).sort((a, b) => a - b);
    const q = (p) => busy[Math.min(busy.length - 1, Math.floor(p * busy.length))];
    return { moves: pts.length - 1, median: +q(0.5).toFixed(1), p90: +q(0.9).toFixed(1), max: +busy[busy.length - 1].toFixed(1), last10: +(times.filter((t) => t > 0.5).slice(-10).reduce((a, b) => a + b, 0) / 10).toFixed(1) };
  };
  const kept = () => page.evaluate(() => {
    const m = Proto.lastMark;
    if (!m) return { growths: Proto.sheetGrowths };
    const c = m.backBuffer.canvas, d = c.getContext('2d').getImageData(0, 0, c.width, c.height).data;
    let h = 2166136261; for (let i = 0; i < d.length; i++) { h ^= d[i]; h = Math.imul(h, 16777619) >>> 0; }
    const facts = { box: m.bounds.toString(), raster: c.width + 'x' + c.height, pixels: h.toString(16), growths: Proto.sheetGrowths };
    m.fullDestroy(); Proto.lastMark = undefined;
    return facts;
  });
  const hold = (tool, rgba) => page.evaluate((tool, rgba) => { world.user.holdDrawingChoice('tool', tool); world.user.holdDrawingChoice('ink', Color.create(...rgba)); world.user.holdDrawingChoice('sizeStep', 2); }, tool, rgba);
  const results = {};
  const note = (name, cost, facts) => { results[name] = Object.assign({}, cost, facts || {}); };

  // (a) a Draw window's drawing: as built, then the plan's design (the hand, straight into the painting)
  await page.evaluate(() => { Proto.enabled = false; window.draw = ImageWdgt.openInWindowAt(new Point(200, 40)); });
  await frames(page, 5);
  const box = await page.evaluate(() => { const w = window.draw.workpiece(); const tl = w.localPointToScreen(w.position()); return [tl.x, tl.y, w.width(), w.height()]; });
  const WIDE = 480, TALL = 200;
  const at = [box[0] + 30, box[1] + 60];
  const strokes = { pencil: ['PencilTool', zigzag(at, WIDE, TALL, 60)], toothpaste: ['ToothpasteTool', zigzag(at, WIDE, TALL, 60)], ellipse: ['EllipseTool', diagonal(at, WIDE, TALL, 60)] };
  const holdOnDraw = (tool, rgba) => page.evaluate((tool, rgba) => { const h = ToolbarWdgt.holderOfDrawingPieceFor(window.draw.workpiece(), 'tool'); h.holdDrawingChoice('tool', tool); h.holdDrawingChoice('ink', Color.create(...rgba)); h.holdDrawingChoice('sizeStep', 2); }, tool, rgba);
  for (const [name, [tool, pts]] of Object.entries(strokes)) {
    await holdOnDraw(tool, [200, 30, 30, 1]);
    await page.evaluate(() => { Proto.enabled = false; });
    note(`drawing ${box[2]}x${box[3]}, as built: ${name}`, await timedStroke(pts));
    await page.evaluate(() => { Proto.enabled = true; });
    note(`drawing ${box[2]}x${box[3]}, the design: ${name}`, await timedStroke(pts));
  }
  // (b) the bare desktop, the same strokes at the same places: the sheet at the desktop's box, then grown
  await page.evaluate(() => { window.draw.fullDestroy(); Proto.enabled = true; });
  await frames(page, 5);
  for (const rgba of [[200, 30, 30, 1], [30, 90, 200, 0.5]]) {
    const inkName = rgba[3] === 1 ? 'opaque' : 'half-transparent';
    for (const [name, [tool, pts]] of Object.entries(strokes)) {
      await hold(tool, rgba);
      const facts = {};
      for (const grows of [false, true]) {
        await page.evaluate((grows) => { Proto.sheetGrows = grows; }, grows);
        const cost = await timedStroke(pts);
        facts[grows] = await kept();
        note(`desktop, sheet ${grows ? 'GROWN with the stroke' : 'at the desktop box '}: ${name} (${inkName})`, cost, facts[grows]);
      }
      results[`   same mark either way: ${name} (${inkName})`] = { box: facts[false].box === facts[true].box, pixels: facts[false].pixels === facts[true].pixels };
    }
  }
  // (c) a stroke across the whole desktop: a mark that IS large
  await hold('PencilTool', [200, 30, 30, 1]);
  for (const grows of [false, true]) {
    await page.evaluate((grows) => { Proto.sheetGrows = grows; }, grows);
    const cost = await timedStroke(zigzag([300, 150], 1400, 500, 60));
    note(`desktop, sheet ${grows ? 'GROWN with the stroke' : 'at the desktop box '}: pencil across 1400x500`, cost, await kept());
  }
  // (d) a Slides page (it keeps a record of each child's place): small, then as large as the screen
  for (const [label, extent] of [['a Slides window', [640, 520]], ['a screen-sized Slides window', [1880, 840]]]) {
    await page.evaluate((extent) => {
      window.slides = world.openFrameWith(new SlideWdgt, new Point(extent[0], extent[1]), new Point(20, 20));
      window.slidePage = (function find(w) { if (w instanceof StretchablePanelWdgt) return w; for (const c of w.children) { const f = find(c); if (f) return f; } })(window.slides);
    }, extent);
    await frames(page, 5);
    const sb = await page.evaluate(() => { const w = window.slidePage; const tl = w.localPointToScreen(w.position()); return [tl.x, tl.y, w.width(), w.height()]; });
    const facts = {};
    for (const grows of [false, true]) {
      await page.evaluate((grows) => { Proto.sheetGrows = grows; }, grows);
      const cost = await timedStroke(zigzag([sb[0] + 30, sb[1] + 60], WIDE, TALL, 60));
      facts[grows] = await kept();
      note(`${label} (page ${sb[2]}x${sb[3]}), sheet ${grows ? 'GROWN with the stroke' : 'at the page box     '}: pencil`, cost, facts[grows]);
    }
    results[`   same mark either way: pencil on ${label}`] = { box: facts[false].box === facts[true].box, pixels: facts[false].pixels === facts[true].pixels };
    await page.evaluate(() => { window.slides.fullDestroy(); });
    await frames(page, 5);
  }
  await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); });
  console.log('== the same stroke on a drawing and on the desktop, ' + tag + '   (a move\'s world cycle, ms)');
  for (const [k, v] of Object.entries(results)) console.log('   ' + k.padEnd(74) + JSON.stringify(v));
  console.log('   console errors: ' + errors.length); for (const e of errors.slice(0, 5)) console.log('     ' + e);
  fs.writeFileSync(path.join(OUT, `cost-samesize-${tag}.json`), JSON.stringify(results, null, 1));
  await page.close();
}

(async () => {
  const browser = await launch();
  try { for (const tag of tags) await run(browser, tag); } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
