'use strict';
// IDENTITY ON A DRAWING: the same real pointer stroke laid through the build's own path (the glass: the
// prototype switched off) and through the prototype (the hand's stroke host, a mark that lands by laying its
// stroke on the painting) must leave the same painting -- and, mid-stroke, the same screen.
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 900 node .scratch/marks-as-widgets/proto-identity.js [tag ...]
const { path, fs, launch, protoPage, frames, shot } = require('./proto-lib.js');
const { decodePNG } = require(path.join(__dirname, '..', '..', 'scripts', 'lib', 'png.js'));
const OUT = path.join(__dirname, process.env.OUT_DIR || 'out');
fs.mkdirSync(OUT, { recursive: true });

const RED = [220, 30, 30, 1], HALF = [220, 30, 30, 0.5];
// offsets from the drawing's top left, in screen pixels
const STROKE = [[60, 60], [90, 70], [140, 120], [200, 110], [260, 180], [300, 90], [120, 150], [330, 200]];
const LEAVES = [[60, 60], [150, 100], [-40, 140], [-60, 220], [120, 260], [260, 300]];
const CASES = [];
for (const tool of ['PencilTool', 'ToothpasteTool', 'SprayTool', 'EraserTool', 'LineTool', 'RectangleTool', 'EllipseTool', 'FilledRectangleTool', 'FilledEllipseTool']) {
  CASES.push({ tool, ink: RED, step: 2, scene: 'plain' });
  CASES.push({ tool, ink: HALF, step: 3, scene: 'plain' });
}
for (const tool of ['PencilTool', 'ToothpasteTool', 'EllipseTool']) {
  CASES.push({ tool, ink: RED, step: 2, scene: 'scaled' });
  CASES.push({ tool, ink: HALF, step: 2, scene: 'scaled' });
}
CASES.push({ tool: 'PencilTool', ink: RED, step: 2, scene: 'leaves' });
CASES.push({ tool: 'EllipseTool', ink: RED, step: 2, scene: 'leaves' });

// FEEDBACK=widget: the new path shows a tool's feedback by the feedback widget; FEEDBACK=only: the "new" path is
// the build's own (the glass) with nothing changed but where its feedback shows
const FEEDBACK = process.env.FEEDBACK;
// STRAIGHT=1: on a drawing the new path lays straight into the painting as the stroke goes (the plan's D15); it needs FEEDBACK=widget
const STRAIGHT = !!process.env.STRAIGHT;
// GROWS=1: the mark's box grows with its stroke, on a drawing too (a widget over the drawing, taken as paint at the
// release); LAND=stamp: the drawing takes it by its stamp verb (default: the mark lays its stroke again)
const GROWS = !!process.env.GROWS, LAND = process.env.LAND || 'relay';
const ONLY = process.env.SCENES ? process.env.SCENES.split(',') : undefined;
if (ONLY) for (let i = CASES.length - 1; i >= 0; i--) if (!ONLY.includes(CASES[i].scene)) CASES.splice(i, 1);
const pngDiff = (a, b) => {
  const A = decodePNG(a), B = decodePNG(b);
  if (A.width !== B.width || A.height !== B.height) return 'size differs';
  const da = A.data || A.rgba || A.pixels, db = B.data || B.rgba || B.pixels;
  let n = 0, max = 0;
  for (let i = 0; i < da.length; i += 4) { let d = 0; for (let c = 0; c < 4; c++) d = Math.max(d, Math.abs(da[i + c] - db[i + c])); if (d) { n++; max = Math.max(max, d); } }
  return n === 0 ? 'identical' : n + ' px differ, max ' + max;
};

async function strokeOn(page, origin, offsets, between) {
  const pts = offsets.map(([x, y]) => [origin[0] + x, origin[1] + y]);
  await page.mouse.move(pts[0][0], pts[0][1]);
  await frames(page, 2);
  await page.mouse.down();
  await frames(page, 2);
  for (const [x, y] of pts.slice(1)) { await page.mouse.move(x, y, { steps: 5 }); await frames(page, 1); }
  await frames(page, 2);
  const mid = between ? await between() : undefined;
  await page.mouse.up();
  await frames(page, 3);
  return mid;
}

async function onePath(page, c, useProto) {
  // the drawing: a Draw window's, or (scene "scaled") a page bare on the desktop, shown larger than its grid
  // once the background is laid; whoever holds its tool holds the choices
  await page.evaluate((useProto, bare, feedback, straight, grows, land) => {
    Proto.sheetGrows = useProto && grows;
    Proto.landBy = land;
    Proto.enabled = useProto && feedback !== 'only';
    Proto.feedbackAsWidget = useProto && !!feedback;
    Proto.straightOnDrawings = useProto && straight;
    Proto.undeclareFeedback();
    if (window.subject) window.subject.root.fullDestroy();
    if (bare) {
      const canvas = new StretchableCanvasWdgt;
      const root = new StretchableWidgetContainerWdgt(canvas);
      world.add(root);
      root.setBounds(new Rectangle(80, 60, 80 + 400, 60 + 300));
      window.subject = { root, canvas: () => canvas, holder: world.user };
    } else {
      const root = ImageWdgt.openInWindowAt(new Point(60, 40));
      window.subject = { root, canvas: () => root.workpiece(), holder: root };
    }
  }, useProto, c.scene === 'scaled', FEEDBACK, STRAIGHT, GROWS, LAND);
  await frames(page, 4);
  const whereNow = () => page.evaluate(() => { const c = window.subject.canvas(); const tl = c.localPointToScreen(c.position()); return [tl.x, tl.y, c.width(), c.height()]; });
  const where = await whereNow();
  const hold = (tool, rgba, step) => page.evaluate((tool, rgba, step) => {
    const h = window.subject.holder; h.holdDrawingChoice('tool', tool); h.holdDrawingChoice('ink', Color.create(...rgba)); h.holdDrawingChoice('sizeStep', step);
  }, tool, rgba, step);
  // a background, so an opaque sheet or a wrong composite would show
  await hold('FilledRectangleTool', [40, 90, 200, 1], 2);
  await strokeOn(page, where, [[40, 40], [250, 160]]);
  await hold('PencilTool', [20, 150, 60, 1], 3);
  await strokeOn(page, where, [[30, 190], [340, 50]]);
  let origin2 = where;
  if (c.scene === 'scaled') {
    await page.evaluate(() => { window.subject.root.setExtent(new Point(548, 411)); });
    await frames(page, 4);
    origin2 = await whereNow();
  }
  await hold(c.tool, c.ink, c.step);
  const clip = { x: origin2[0], y: origin2[1], width: origin2[2], height: origin2[3] };
  const mid = await strokeOn(page, origin2, c.scene === 'leaves' ? LEAVES : STROKE, async () => page.screenshot({ clip }));
  const facts = await page.evaluate(() => {
    const c = window.subject.canvas();
    const buf = c.behindTheScenesBackBuffer;
    const data = c.behindTheScenesBackBufferContext.getImageData(0, 0, buf.width, buf.height);
    return { w: buf.width, h: buf.height, grid: c.drawingExtent().toString(), extent: c.extent().toString(), strokes: c.strokesBegun, undo: c.canUndo(),
      children: c.children.map((e) => e.constructor.name).join(','), data: Array.from(data.data),
      feedback: Proto.feedback ? Proto.feedback.bounds.toString() : (c.paintSurface() && c.paintSurface()._previewShown ? 'on the glass' : 'none'), reconciles: Proto.feedbackReconciles };
  });
  const after = await page.screenshot({ clip });
  await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); });
  return { facts, mid, after, origin: origin2 };
}

(async () => {
  const tags = process.argv.slice(2).length ? process.argv.slice(2) : ['sw@1', 'sw@2', 'native@1', 'native@2'];
  const all = [];
  const browser = await launch();
  try {
    for (const tag of tags) {
      const { page, errors } = await protoPage(browser, tag);
      console.log('\n== ' + tag + '   (pixel ratio in page: ' + (await page.evaluate(() => ceilPixelRatio)) + ')');
      for (const c of CASES) {
        const oldPath = await onePath(page, c, false);
        const newPath = await onePath(page, c, true);
        const a = oldPath.facts.data, b = newPath.facts.data;
        let differing = 0, max = 0;
        if (a.length !== b.length) differing = -1;
        else for (let i = 0; i < a.length; i += 4) { let d = 0; for (let k = 0; k < 4; k++) d = Math.max(d, Math.abs(a[i + k] - b[i + k])); if (d) { differing++; max = Math.max(max, d); } }
        const painting = differing === 0 ? 'identical' : differing < 0 ? 'SIZE differs' : differing + ' px differ, max ' + max;
        const row = { tag, tool: c.tool, ink: c.ink.join(','), scene: c.scene, painting, midStroke: pngDiff(oldPath.mid, newPath.mid), afterStroke: pngDiff(oldPath.after, newPath.after),
          grid: newPath.facts.grid, extent: newPath.facts.extent, strokes: [oldPath.facts.strokes, newPath.facts.strokes], children: newPath.facts.children };
        all.push(row);
        console.log('   ' + (c.tool + ' [' + row.ink + '] ' + c.scene).padEnd(46) + ' painting: ' + painting.padEnd(30) + ' mid-stroke screen: ' + row.midStroke.padEnd(26) + ' after: ' + row.afterStroke.padEnd(26) +
          ' | grid ' + row.grid + ' shown ' + row.extent + ' feedback at rest: ' + oldPath.facts.feedback + ' / ' + newPath.facts.feedback + ' children ' + row.children);
        const inkTag = c.ink === HALF ? '-half' : '';
        if (c.scene === 'leaves' || (c.scene === 'scaled' && (c.ink === RED || GROWS)) || (GROWS && c.ink === HALF)) {
          fs.writeFileSync(path.join(OUT, `identity-${tag}-${c.tool}-${c.scene}${inkTag}-old.png`), oldPath.after);
          fs.writeFileSync(path.join(OUT, `identity-${tag}-${c.tool}-${c.scene}${inkTag}-new.png`), newPath.after);
          fs.writeFileSync(path.join(OUT, `identity-${tag}-${c.tool}-${c.scene}${inkTag}-old-mid.png`), oldPath.mid);
          fs.writeFileSync(path.join(OUT, `identity-${tag}-${c.tool}-${c.scene}${inkTag}-new-mid.png`), newPath.mid);
        }
      }
      for (const e of errors.slice(0, 8)) console.log('   console error: ' + e);
      console.log('   console errors: ' + errors.length);
      await page.close();
    }
  } finally { await browser.close(); }
  fs.writeFileSync(path.join(OUT, 'identity' + (STRAIGHT ? '-straight' : '') + (GROWS ? '-grows-land-' + LAND : '') + (FEEDBACK ? '-feedback-' + FEEDBACK : '') + (ONLY ? '-' + ONLY.join('-') : '') + '-' + tags.join('-') + '.json'), JSON.stringify(all, null, 1));
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
