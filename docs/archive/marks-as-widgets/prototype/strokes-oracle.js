'use strict';
// THE STROKES ORACLE of the marks-as-widgets plan (Fizzygum/docs/archive/marks-as-widgets/): what real pointer
// strokes on a drawing leave, RECORDED on the build as it stands before the plan's first unit and COMPARED after
// each unit of its Run A, which is meant to change none of it.
//
// It depends on nothing the plan renames or removes: it finds a tool class by either of its names (XTool before
// the plan's P2, XMarkWdgt after), holds it through the holders' public verb, strokes with real mouse events and
// reads the drawing's painting buffer. No prototype is injected.
//
//   cd Fizzygum-tests
//   node .scratch/marks-as-widgets/strokes-oracle.js record  [tag ...]     writes .scratch/marks-as-widgets/oracle/
//   node .scratch/marks-as-widgets/strokes-oracle.js compare [tag ...]     exit 0: nothing moved; 1: something did
//   ... compare --plant        moves one point of every stroke by a pixel: the comparison must then FAIL (its proof)
//   ... compare --from-p6      from the plan's P6 on (below); record --from-p6 keeps what P6 moved, once looked at
//
// Tags: sw@1 sw@2 native@1 native@2 (default: sw@1 sw@2, the configurations every reference picture is taken on).
// Per case it keeps three things: the painting (a hash of its pixels), the screen in the middle of the stroke (a
// shape's preview shows there) and the screen at rest after it (the pen's outline shows there).
// The two "leaves" cases (a stroke that leaves the drawing and returns) are EXPECTED to change at the plan's P5
// and only there; the comparison reports them apart and they never fail it.
//
// FROM THE PLAN'S P6 ON (`compare --from-p6`) a stroke on a drawing is a mark standing OVER the drawing until its
// release, its ink at the drawing's own pixels, and the drawing then lays the mark's raster into its painting,
// pixel for pixel. Every OPAQUE ink is held exactly as before in its painting and on the screen at rest, on the
// drawing at its own size and on the drawing shown scaled; at the drawing's own size also during the stroke.
// P6 may move, and moves nothing else:
//   - a HALF-TRANSPARENT ink, within 3 levels of 255: its painting and the screen at rest (REST_MAY_DIFFER_FROM_P6)
//     and, for a brush or a fill, the screen during the stroke (the whole stroke is composited over the drawing
//     once, where each dab was);
//   - the screen DURING a brush's stroke or a fill on the drawing shown scaled (MID_MAY_DIFFER_FROM_P6), by any
//     difference: the open mark's raster is stretched apart from the painting under it, and the two blend
//     differently in the pixels along the ink's edge.
// Such a case is reported apart and does not fail the run. `record --from-p6`, run once P6's pictures have been
// looked at, keeps what P6 moved and nothing else (<name>-mid.p6.png, <name>-after.p6.png, the paintings in
// <tag>.p6.json); from then on `compare --from-p6` holds those exactly too.
//
// THE ORACLE'S OWN PROOF of that mode, on a build from BEFORE the plan: ORACLE_PROTOTYPE=<state> injects the
// plan's prototype (proto-page.js, beside this file), so the strokes played are that state's: `runA` (the hand
// lays the stroke straight into the drawing, feedback on its own widget: the plan's P5) and `design` (a mark over
// the drawing at the drawing's pixels, taken pixel for pixel: P6); `stamped`, `laidAgain` and `hybrid` are the
// three ways of taking the mark the plan rejects (its section 10). ORACLE_DIR=<folder> keeps the record
// somewhere else than oracle/, so a proof never touches the record of the real build. The lines are in the
// prototype's README.
// Run it alone: like every headless rig here it must not share the machine with another browser rig.
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');
const TESTS_REPO = path.resolve(__dirname, '..', '..');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const { decodePNG } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'png.js'));
const BUILD = path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest');
const DIR = path.resolve(__dirname, process.env.ORACLE_DIR || 'oracle');
const CONFIGS = {
  'sw@1': { file: 'index-sw.html', dpr: 1 }, 'sw@2': { file: 'index-sw.html', dpr: 2 },
  'native@1': { file: 'index.html', dpr: 1 }, 'native@2': { file: 'index.html', dpr: 2 },
};

const args = process.argv.slice(2);
const mode = args.shift();
const plant = args.includes('--plant');
const fromP6 = args.includes('--from-p6');
const PROTOTYPE_STATES = {
  runA: { say: 'the hand lays the stroke straight into the drawing, feedback on its own widget (P5)', straightOnDrawings: true },
  design: { say: 'a mark over the drawing at the drawing\'s own pixels, shown stretched as the painting is, taken pixel for pixel (P6)', sheetGrows: true, landBy: 'pixels', fillThroughTheMark: true },
  stamped: { say: 'REJECTED: a mark over the drawing at the screen\'s pixels, its picture taken by the drawing\'s stamp verb (resampled where the drawing shows scaled)', sheetGrows: true, landBy: 'stamp', fillThroughTheMark: true },
  laidAgain: { say: 'REJECTED: a mark over the drawing, its stroke laid again into the painting at the release', sheetGrows: true, landBy: 'relay', fillThroughTheMark: true },
  hybrid: { say: 'REJECTED: a mark over the drawing, its picture stamped where the drawing shows at its own size, its stroke laid again where it shows scaled', sheetGrows: true, landBy: 'picture', fillThroughTheMark: true },
};
const withPrototype = process.env.ORACLE_PROTOTYPE;
const tags = args.filter((a) => !a.startsWith('--'));
if (!tags.length) tags.push('sw@1', 'sw@2');
if (mode !== 'record' && mode !== 'compare') { console.error('usage: strokes-oracle.js record|compare [--plant] [--from-p6] [tag ...]'); process.exit(2); }
if (plant && mode !== 'compare') { console.error('--plant goes with compare'); process.exit(2); }
if (withPrototype && !PROTOTYPE_STATES[withPrototype]) { console.error('ORACLE_PROTOTYPE is one of: ' + Object.keys(PROTOTYPE_STATES).join(', ')); process.exit(2); }

const RED = [220, 30, 30, 1], HALF = [220, 30, 30, 0.5];
// offsets from the drawing's top left, in screen pixels
const STROKE = [[60, 60], [90, 70], [140, 120], [200, 110], [260, 180], [300, 90], [120, 150], [330, 200]];
const LEAVES = [[60, 60], [150, 100], [-40, 140], [-60, 220], [120, 260], [260, 300]];
const CASES = [];
for (const tool of ['Pencil', 'Toothpaste', 'Spray', 'Eraser', 'Line', 'Rectangle', 'Ellipse', 'FilledRectangle', 'FilledEllipse']) {
  CASES.push({ tool, ink: RED, step: 2, scene: 'plain' });
  CASES.push({ tool, ink: HALF, step: 3, scene: 'plain' });
}
for (const tool of ['Pencil', 'Toothpaste', 'Ellipse']) {
  CASES.push({ tool, ink: RED, step: 2, scene: 'scaled' });
  CASES.push({ tool, ink: HALF, step: 2, scene: 'scaled' });
}
CASES.push({ tool: 'Pencil', ink: RED, step: 2, scene: 'leaves' });
CASES.push({ tool: 'Ellipse', ink: RED, step: 2, scene: 'leaves' });
// a fill: one press inside the background's rectangle, the release two frames later
const FILL_AT = [[100, 100]];
CASES.push({ tool: 'Fill', ink: RED, step: 2, scene: 'plain' });
CASES.push({ tool: 'Fill', ink: HALF, step: 2, scene: 'plain' });
CASES.push({ tool: 'Fill', ink: RED, step: 2, scene: 'scaled' });
CASES.push({ tool: 'Fill', ink: HALF, step: 2, scene: 'scaled' });
// what lays ink while the button is down (a shape lays at the release: its drag shows feedback alone)
const LAYS_AS_IT_GOES = ['Pencil', 'Toothpaste', 'Spray', 'Eraser', 'Fill'];
// the most a mid-stroke picture may differ from P0's from the plan's P6 on (levels of 255), or 0: not at all
const MID_MAY_DIFFER_FROM_P6 = (c) => {
  if (!LAYS_AS_IT_GOES.includes(c.tool)) return 0;
  if (c.scene === 'scaled') return 255;
  return c.scene === 'plain' && c.ink[3] < 1 ? 3 : 0;
};
// the most the painting and the screen at rest may differ from the plan's P6 on (levels of 255), or 0: not at all
const REST_MAY_DIFFER_FROM_P6 = (c) => ((c.scene === 'plain' || c.scene === 'scaled') && c.ink[3] < 1 ? 3 : 0);
const within = (difference, bound) => difference !== 'size differs' && (difference === 'identical' || Number(difference.split('max ')[1]) <= bound);
const nameOf = (tag, c) => `${tag}-${c.tool}-${c.ink[3] === 1 ? 'opaque' : 'half'}-${c.scene}`;

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const frames = (page, n) => page.evaluate((n) => new Promise((done) => { const tick = () => (n-- <= 0 ? done() : requestAnimationFrame(tick)); tick(); }), n);
const pngDiff = (a, b) => {
  const A = decodePNG(a), B = decodePNG(b);
  if (A.width !== B.width || A.height !== B.height) return 'size differs';
  const da = A.data || A.rgba || A.pixels, db = B.data || B.rgba || B.pixels;
  let n = 0, max = 0;
  for (let i = 0; i < da.length; i += 4) { let d = 0; for (let k = 0; k < 4; k++) d = Math.max(d, Math.abs(da[i + k] - db[i + k])); if (d) { n++; max = Math.max(max, d); } }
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

async function oneCase(page, c) {
  // the drawing: a Draw window's, or (scene "scaled") a drawing bare on the desktop, shown larger than its grid
  // once a background is laid; whoever holds its tool holds the choices
  await page.evaluate((bare) => {
    if (window.oracleSubject) window.oracleSubject.root.fullDestroy();
    if (bare) {
      const canvas = new StretchableCanvasWdgt;
      const root = new StretchableWidgetContainerWdgt(canvas);
      world.add(root);
      root.setBounds(new Rectangle(80, 60, 80 + 400, 60 + 300));
      window.oracleSubject = { root, canvas: () => canvas, holder: world.user };
    } else {
      const root = ImageWdgt.openInWindowAt(new Point(60, 40));
      window.oracleSubject = { root, canvas: () => root.workpiece(), holder: root };
    }
  }, c.scene === 'scaled');
  await frames(page, 4);
  const whereNow = () => page.evaluate(() => { const c = window.oracleSubject.canvas(); const tl = c.localPointToScreen(c.position()); return [tl.x, tl.y, c.width(), c.height()]; });
  const where = await whereNow();
  const hold = (tool, rgba, step) => page.evaluate((tool, rgba, step) => {
    // a tool class by either of its names: XTool before the plan's P2, XMarkWdgt after
    const name = classNamed(tool + 'Tool') ? tool + 'Tool' : tool + 'MarkWdgt';
    if (!classNamed(name)) throw new Error('no tool class is called ' + tool + 'Tool or ' + name);
    const h = window.oracleSubject.holder;
    h.holdDrawingChoice('tool', name); h.holdDrawingChoice('ink', Color.create(...rgba)); h.holdDrawingChoice('sizeStep', step);
  }, tool, rgba, step);
  // a background, so a wrong composite would show
  await hold('FilledRectangle', [40, 90, 200, 1], 2);
  await strokeOn(page, where, [[40, 40], [250, 160]]);
  await hold('Pencil', [20, 150, 60, 1], 3);
  await strokeOn(page, where, [[30, 190], [340, 50]]);
  let origin = where;
  if (c.scene === 'scaled') {
    await page.evaluate(() => { window.oracleSubject.root.setExtent(new Point(548, 411)); });
    await frames(page, 4);
    origin = await whereNow();
  }
  await hold(c.tool, c.ink, c.step);
  const clip = { x: origin[0], y: origin[1], width: origin[2], height: origin[3] };
  const offsets = (c.tool === 'Fill' ? FILL_AT : c.scene === 'leaves' ? LEAVES : STROKE).map(([x, y], i) => (plant && i === 3 ? [x + 1, y] : [x, y]));
  const mid = await strokeOn(page, origin, offsets, async () => page.screenshot({ clip }));
  const painting = await page.evaluate(() => {
    const c = window.oracleSubject.canvas();
    const buf = c.behindTheScenesBackBuffer;
    return { w: buf.width, h: buf.height, data: Array.from(c.behindTheScenesBackBufferContext.getImageData(0, 0, buf.width, buf.height).data) };
  });
  const after = await page.screenshot({ clip });
  await page.evaluate(() => { window.oracleSubject.holder.holdDrawingChoice('tool', undefined); world.user.holdDrawingChoice('tool', undefined); });
  const hash = crypto.createHash('sha256').update(Buffer.from(painting.data)).digest('hex');
  return { painting: painting.w + 'x' + painting.h + ' ' + hash, mid, after };
}

(async () => {
  fs.mkdirSync(DIR, { recursive: true });
  console.log(`strokes oracle: ${mode}${plant ? ' (PLANTED: one point of every stroke moved a pixel)' : ''}, configurations: ${tags.join(' ')}`);
  let moved = 0, expected = 0, midAsExpected = 0, restAsExpected = 0, cases = 0, errorCount = 0;
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox', '--disable-renderer-backgrounding', '--disable-background-timer-throttling'] });
  try {
    for (const tag of tags) {
      const cfg = CONFIGS[tag];
      if (!cfg) throw new Error('no configuration is called ' + tag);
      const recordPath = path.join(DIR, tag + '.json');
      const recorded = mode === 'compare' ? JSON.parse(fs.readFileSync(recordPath, 'utf8')) : {};
      // a comparison's pictures (*.now.png) are this run's: the ones an earlier comparison left for this
      // configuration go first, so that a picture beside a record always belongs to the run that printed it
      if (mode === 'compare') for (const each of fs.readdirSync(DIR)) if (each.startsWith(tag + '-') && each.endsWith('.now.png')) fs.unlinkSync(path.join(DIR, each));
      const errors = [];
      const page = await browser.newPage();
      page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
      page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
      await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: cfg.dpr });
      await page.goto('file://' + path.join(BUILD, cfg.file) + '?intro=0', { waitUntil: 'load', timeout: 120000 });
      const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
      if (!boot.started) throw new Error(notStartedLine(boot));
      await sleep(1000);
      await page.mouse.move(5, 5);
      await page.evaluate(async () => { await world.parts.ensureAllLoaded(['authoring']); });
      if (withPrototype) {
        await page.addScriptTag({ path: path.join(__dirname, 'proto-page.js') });
        await page.evaluate((state) => {
          Proto.install();
          Proto.enabled = true; Proto.feedbackAsWidget = true;
          Proto.straightOnDrawings = !!state.straightOnDrawings; Proto.sheetGrows = !!state.sheetGrows;
          Proto.landBy = state.landBy || 'relay'; Proto.fillThroughTheMark = !!state.fillThroughTheMark;
          world.user.holdDrawingChoice('tool', undefined);
        }, PROTOTYPE_STATES[withPrototype]);
      }
      console.log('\n== ' + tag + (withPrototype ? '   (the plan\'s prototype injected: ' + PROTOTYPE_STATES[withPrototype].say + ')' : ''));
      // what `record --from-p6` kept of the paintings P6 moved: held exactly from then on
      const p6Path = path.join(DIR, tag + '.p6.json');
      const pinned = fromP6 && mode === 'compare' && fs.existsSync(p6Path) ? JSON.parse(fs.readFileSync(p6Path, 'utf8')) : {};
      const pinning = {};
      for (const c of CASES) {
        const name = nameOf(tag, c);
        const got = await oneCase(page, c);
        cases++;
        const midBound = fromP6 ? MID_MAY_DIFFER_FROM_P6(c) : 0, restBound = fromP6 ? REST_MAY_DIFFER_FROM_P6(c) : 0;
        const p6Mid = path.join(DIR, name + '-mid.p6.png'), p6After = path.join(DIR, name + '-after.p6.png');
        if (mode === 'record' && fromP6) {
          // what P6 is allowed to move, as it is once P6 has moved it: nothing else is written
          if (midBound) fs.writeFileSync(p6Mid, got.mid);
          if (restBound) { fs.writeFileSync(p6After, got.after); pinning[name] = got.painting; }
          if (midBound || restBound) console.log('   recorded ' + name + ' (from P6 on:' + (midBound ? ' the screen during the stroke' : '') + (midBound && restBound ? ',' : '') + (restBound ? ' the painting and the screen at rest' : '') + ')');
          continue;
        }
        if (mode === 'record') {
          recorded[name] = got.painting;
          fs.writeFileSync(path.join(DIR, name + '-mid.png'), got.mid);
          fs.writeFileSync(path.join(DIR, name + '-after.png'), got.after);
          console.log('   recorded ' + name);
          continue;
        }
        if (!(name in recorded)) throw new Error('no record of ' + name + ': record again (the oracle has cases its record lacks)');
        const midHeld = !!midBound && fs.existsSync(p6Mid), restHeld = !!restBound && (name in pinned);
        const painting = (restHeld ? pinned[name] : recorded[name]) === got.painting ? 'identical' : 'DIFFERS';
        const mid = pngDiff(fs.readFileSync(midHeld ? p6Mid : path.join(DIR, name + '-mid.png')), got.mid);
        const after = pngDiff(fs.readFileSync(restHeld ? p6After : path.join(DIR, name + '-after.png')), got.after);
        // a case P6 may move, not yet kept by record --from-p6: within its bound it is reported apart
        const midAllowed = !!midBound && !midHeld && within(mid, midBound);
        const restAllowed = !!restBound && !restHeld && within(after, restBound);
        const same = (painting === 'identical' || restAllowed) && (mid === 'identical' || midAllowed) && (after === 'identical' || restAllowed);
        const midDiffers = same && mid !== 'identical', restDiffers = same && (after !== 'identical' || painting !== 'identical');
        if (!same) { if (c.scene === 'leaves') expected++; else moved++; }
        if (!same || midDiffers) fs.writeFileSync(path.join(DIR, name + '-mid.now.png'), got.mid);
        if (!same || restDiffers) fs.writeFileSync(path.join(DIR, name + '-after.now.png'), got.after);
        if (midDiffers) midAsExpected++;
        if (restDiffers) restAsExpected++;
        const bound = (b) => (b === 255 ? 'any difference' : b + ' levels');
        console.log('   ' + name.padEnd(44) + (same
          ? (midDiffers || restDiffers
            ? 'as P6 may:' + (restDiffers ? `   painting: ${painting}   at rest: ${after} (allowed: ${bound(restBound)})` : '') + (midDiffers ? `   during the stroke: ${mid} (allowed: ${bound(midBound)})` : '')
            : 'identical' + (midHeld || restHeld ? ' (to what record --from-p6 kept)' : ''))
          : `painting: ${painting}   during the stroke: ${mid}   at rest: ${after}` + (c.scene === 'leaves' ? '   (a leaving stroke: expected to change at P5)' : '   <== MOVED')));
      }
      if (mode === 'record' && !fromP6) fs.writeFileSync(recordPath, JSON.stringify(recorded, null, 1));
      if (mode === 'record' && fromP6) fs.writeFileSync(p6Path, JSON.stringify(pinning, null, 1));
      for (const e of errors.slice(0, 8)) console.log('   console error: ' + e);
      console.log('   console errors: ' + errors.length);
      errorCount += errors.length;
      await page.close();
    }
  } finally { await browser.close(); }
  if (mode === 'record') { console.log(`\nSTROKES ORACLE RECORDED${fromP6 ? ' (what P6 moved, and nothing else)' : ''}: ${cases} cases in ${DIR}` + (errorCount ? `, ${errorCount} console errors (look at them)` : '')); process.exit(errorCount ? 1 : 0); }
  console.log(`\nSTROKES ORACLE ${moved || errorCount ? 'FAILED' : 'OK'}: ${cases} cases, ${moved} moved, ${expected} leaving strokes changed (expected from P5 on), ` +
    (fromP6 ? `${midAsExpected} differ during the stroke and ${restAsExpected} at rest as P6 may (look at their *.now.png once, then record --from-p6), ` : '') + `${errorCount} console errors` +
    (moved ? `; the pictures as they are now are beside the recorded ones in ${DIR} (*.now.png)` : ''));
  process.exit(moved || errorCount ? 1 : 0);
})().catch((e) => { console.error('STROKES ORACLE INVALID (measured nothing): ' + (e && e.stack || e)); process.exit(2); });
