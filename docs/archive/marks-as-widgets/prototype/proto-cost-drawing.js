'use strict';
// A STROKE ON A DRAWING, FOUR WAYS: what a pointer move costs (the world cycle's time), and what the release
// costs, on a Draw window's drawing and on a drawing the size of the screen:
//   as built      the glass lays the stroke into the painting as it goes
//   straight      the hand lays the stroke straight into the painting (the plan's former D15)
//   widget/relay  the stroke is a mark over the drawing, its box grown with the stroke; at the release the mark
//                 lays its stroke again into the painting and goes
//   widget/stamp  the same mark; at the release the drawing's stamp verb takes its picture
//   widget/pixels the mark's raster is at the drawing's own pixels (shown stretched where the drawing shows
//                 scaled); at the release the drawing lays it pixel for pixel
// and on a drawing shown SCALED (grid 800 x 500 shown 1096 x 685), a scene the first runs did not have.
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 900 node .scratch/marks-as-widgets/proto-cost-drawing.js sw@2 sw@1 native@2 native@1
const { path, fs, launch, protoPage, frames } = require('./proto-lib.js');
const OUT = path.join(__dirname, 'out');
fs.mkdirSync(OUT, { recursive: true });
const tags = process.argv.slice(2);

const zigzag = (origin, wide, tall, moves) => { const pts = []; for (let i = 0; i <= moves; i++) pts.push([origin[0] + Math.round(wide * i / moves), origin[1] + ((i % 2) ? tall : 0) + Math.round(8 * Math.sin(i))]); return pts; };
const diagonal = (origin, wide, tall, moves) => { const pts = []; for (let i = 0; i <= moves; i++) pts.push([origin[0] + Math.round(wide * i / moves), origin[1] + Math.round(tall * i / moves)]); return pts; };
const WAYS = {
  'as built': { enabled: false },
  'straight': { enabled: true, straightOnDrawings: true, sheetGrows: false },
  'widget, taken by a re-lay': { enabled: true, straightOnDrawings: false, sheetGrows: true, landBy: 'relay' },
  'widget, taken by the stamp': { enabled: true, straightOnDrawings: false, sheetGrows: true, landBy: 'stamp' },
  'widget, taken pixel for pixel': { enabled: true, straightOnDrawings: false, sheetGrows: true, landBy: 'pixels' },
};
// WAYS_ONLY="as built|widget, taken pixel for pixel": only some of the ways
const ONLY = process.env.WAYS_ONLY ? process.env.WAYS_ONLY.split('|') : undefined;
// OUT_NAME=cost-drawing-pixels: the results under another name, beside an earlier run's
const OUT_NAME = process.env.OUT_NAME || 'cost-drawing';
// SHOWN_KEPT=1: a drawing redraws the buffer it shows only when its painting or its size changed (the plan's
// "A drawing redraws what it shows only when it changed"), where as built it redraws it at every paint. The
// patch covers what a stroke meets (the painting's funnel, a new front buffer, a new extent) and nothing else:
// an undo, a clear by another path, a paper change and a load are NOT covered here.
const SHOWN_KEPT = process.env.SHOWN_KEPT === '1';
// SCENES_ONLY="a drawing shown scaled, grid 800x500": only some of the scenes
const SCENES_ONLY = process.env.SCENES_ONLY ? process.env.SCENES_ONLY.split('|') : undefined;

async function run(browser, tag) {
  const { page, errors } = await protoPage(browser, tag, { width: 1920, height: 880 });
  await page.evaluate(() => {
    const cycle = world.doOneCycle;
    world.doOneCycle = function () { const t = performance.now(); const r = cycle.apply(this, arguments); if (Proto.cycleTimes) Proto.cycleTimes.push(performance.now() - t); return r; };
  });
  if (SHOWN_KEPT) await page.evaluate(() => {
    const C = StretchableCanvasWdgt.prototype;
    const refresh = C._createRefreshOrGetBackBuffer, funnel = C.getContextForPainting, front = C._createNewFrontFacingBuffer;
    C.getContextForPainting = function (damage) { this.__shownIsStale = true; return funnel.call(this, damage); };
    C._createNewFrontFacingBuffer = function (extent) { this.__shownIsStale = true; return front.call(this, extent); };
    C._createRefreshOrGetBackBuffer = function () {
      if (this.backBuffer && this.__shownIsStale === false && this.__shownAt && this.__shownAt.equals(this.extent())) { window.__shownKept = (window.__shownKept || 0) + 1; return this.backBuffer; }
      const answer = refresh.call(this); this.__shownIsStale = false; this.__shownAt = this.extent(); window.__shownRedrawn = (window.__shownRedrawn || 0) + 1; return answer;
    };
  });
  const timedStroke = async (pts) => {
    await page.mouse.move(pts[0][0], pts[0][1]); await frames(page, 2);
    await page.mouse.down(); await frames(page, 2);
    await page.evaluate(() => { Proto.cycleTimes = []; });
    for (const [x, y] of pts.slice(1)) { await page.mouse.move(x, y); await frames(page, 1); }
    const times = await page.evaluate(() => { const t = Proto.cycleTimes; Proto.cycleTimes = []; return t; });
    await page.mouse.up(); await frames(page, 3);
    const release = await page.evaluate(() => { const t = Proto.cycleTimes; Proto.cycleTimes = undefined; return Math.max.apply(null, t); });
    const busy = times.slice().sort((a, b) => b - a).slice(0, pts.length - 1).sort((a, b) => a - b);
    const q = (p) => busy[Math.min(busy.length - 1, Math.floor(p * busy.length))];
    return { median: +q(0.5).toFixed(1), p90: +q(0.9).toFixed(1), release: +release.toFixed(1) };
  };
  const paintingHash = () => page.evaluate(() => {
    const c = window.canvasOf(); const buf = c.behindTheScenesBackBuffer;
    const d = c.behindTheScenesBackBufferContext.getImageData(0, 0, buf.width, buf.height).data;
    let h = 2166136261; for (let i = 0; i < d.length; i++) { h ^= d[i]; h = Math.imul(h, 16777619) >>> 0; }
    return h.toString(16);
  });
  const results = {};
  const scenes = [
    ['a Draw window', async () => page.evaluate(() => { window.root = ImageWdgt.openInWindowAt(new Point(200, 40)); window.canvasOf = () => window.root.workpiece(); window.holder = window.root; })],
    ['a screen-sized drawing', async () => page.evaluate(() => { const canvas = new StretchableCanvasWdgt; window.root = new StretchableWidgetContainerWdgt(canvas); world.add(window.root); window.root.setBounds(new Rectangle(10, 10, 1910, 870)); window.canvasOf = () => canvas; window.holder = world.user; })],
    ['a drawing shown scaled, grid 800x500', async () => page.evaluate(() => {
      const canvas = new StretchableCanvasWdgt; window.root = new StretchableWidgetContainerWdgt(canvas); world.add(window.root);
      window.root.setBounds(new Rectangle(40, 40, 840, 540));
      // a first paint fixes the drawing's grid at 800 x 500; the larger box then shows it scaled
      const context = canvas.getContextForPainting(); context.fillStyle = 'rgb(40,90,200)'; context.fillRect(40, 300, 300, 150);
      window.root.setExtent(new Point(1096, 685));
      window.canvasOf = () => canvas; window.holder = world.user;
    })],
  ];
  for (const [sceneName, build] of scenes.filter(([name]) => !SCENES_ONLY || SCENES_ONLY.includes(name))) {
    for (const [tool, shape, rgba] of [['PencilTool', 'zigzag', [200, 30, 30, 1]], ['ToothpasteTool', 'zigzag', [30, 90, 200, 0.5]], ['EllipseTool', 'diagonal', [200, 30, 30, 1]]]) {
      const hashes = {};
      for (const [wayName, way] of Object.entries(WAYS).filter(([name]) => !ONLY || ONLY.includes(name))) {
        // a fresh drawing for each way, so each paints the same stroke onto the same paper with the same seed
        await build();
        await frames(page, 5);
        const box = await page.evaluate(() => { const w = window.canvasOf(); const tl = w.localPointToScreen(w.position()); return [tl.x, tl.y, w.width(), w.height()]; });
        await page.evaluate((way, tool, rgba) => {
          Proto.enabled = way.enabled; Proto.straightOnDrawings = !!way.straightOnDrawings; Proto.sheetGrows = !!way.sheetGrows; Proto.landBy = way.landBy || 'relay';
          Proto.feedbackAsWidget = way.enabled;
          Proto.undeclareFeedback();
          const h = window.holder; h.holdDrawingChoice('tool', tool); h.holdDrawingChoice('ink', Color.create(...rgba)); h.holdDrawingChoice('sizeStep', 2);
        }, way, tool, rgba);
        const at = [box[0] + 30, box[1] + 60];
        const pts = shape === 'zigzag' ? zigzag(at, 480, 200, 60) : diagonal(at, 480, 200, 60);
        const cost = await timedStroke(pts);
        hashes[wayName] = await paintingHash();
        // the drawing as it shows at rest, the pointer moved off it (its box alone: the desktop's clock is elsewhere)
        await page.mouse.move(Math.min(1915, box[0] + box[2] + 30), Math.min(875, box[1] + box[3] + 30)); await frames(page, 3);
        const shown = require('crypto').createHash('sha1').update(await page.screenshot({ clip: { x: box[0], y: box[1], width: box[2], height: box[3] } })).digest('hex').slice(0, 12);
        const counts = await page.evaluate(() => { const c = [window.__shownRedrawn || 0, window.__shownKept || 0]; window.__shownRedrawn = 0; window.__shownKept = 0; return c; });
        results[`${sceneName} (${box[2]}x${box[3]}), ${tool.replace('Tool', '').toLowerCase()}${rgba[3] < 1 ? ' half-transparent' : ''}: ${wayName}`] = Object.assign(cost, { painting: hashes[wayName] === hashes['as built'] ? 'as built' : 'DIFFERS', shown, redrawn: counts[0], kept: counts[1] });
        await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); Proto.undeclareFeedback(); window.root.fullDestroy(); });
        await frames(page, 3);
      }
    }
  }
  console.log('== a stroke on a drawing, ' + (SHOWN_KEPT ? 'the shown buffer KEPT until the painting changes, ' : '') + tag + '   (ms: a move\'s cycle median / 90th percentile; the release\'s cycle)');
  for (const [k, v] of Object.entries(results)) console.log('   ' + k.padEnd(92) + JSON.stringify(v));
  console.log('   console errors: ' + errors.length); for (const e of errors.slice(0, 5)) console.log('     ' + e);
  fs.writeFileSync(path.join(OUT, `${OUT_NAME}-${tag}.json`), JSON.stringify(results, null, 1));
  await page.close();
}

(async () => {
  const browser = await launch();
  try { for (const tag of tags) await run(browser, tag); } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
