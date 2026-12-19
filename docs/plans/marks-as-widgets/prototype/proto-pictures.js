'use strict';
// THE LOOK, and how marks behave as widgets: real pointer strokes through the prototype on a slide, on the
// desktop and on a turned slide; a window resized under its marks; a mark picked up by its ink, and one
// dropped on a drawing. Pictures go to out/, facts to out/pictures-<tag>.json.
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 900 node .scratch/marks-as-widgets/proto-pictures.js [tag ...]
const { path, fs, launch, protoPage, frames, shot } = require('./proto-lib.js');
const OUT = path.join(__dirname, process.env.OUT_DIR || 'out');
fs.mkdirSync(OUT, { recursive: true });

const INKS = { red: [200, 30, 30, 1], orange: [240, 140, 20, 1], green: [20, 140, 60, 1], black: [0, 0, 0, 1], blue: [30, 90, 200, 1], purple: [130, 50, 170, 1], teal: [0, 130, 140, 0.6] };

async function stroke(page, origin, offsets, steps) {
  const pts = offsets.map(([x, y]) => [origin[0] + x, origin[1] + y]);
  await page.mouse.move(pts[0][0], pts[0][1]);
  await frames(page, 2);
  await page.mouse.down();
  await frames(page, 2);
  for (const [x, y] of pts.slice(1)) { await page.mouse.move(x, y, { steps: steps || 6 }); await frames(page, 1); }
  await frames(page, 2);
  await page.mouse.up();
  await frames(page, 3);
}
const hold = (page, tool, ink, step) => page.evaluate((tool, rgba, step) => {
  world.user.holdDrawingChoice('tool', tool);
  if (rgba) world.user.holdDrawingChoice('ink', Color.create(...rgba));
  if (step) world.user.holdDrawingChoice('sizeStep', step);
}, tool, ink, step);
const screenBoxOf = (page, expr) => page.evaluate((expr) => { const w = eval(expr); const tl = w.localPointToScreen(w.position()); return [tl.x, tl.y, w.width(), w.height()]; }, expr);

// the strokes of the slide scene, offsets from the page's top left
async function layTheSlideScene(page, origin) {
  await hold(page, 'EllipseTool', INKS.red, 2);
  await stroke(page, origin, [[30, 24], [100, 60], [170, 120]]);
  await hold(page, 'FilledEllipseTool', INKS.orange, 2);
  await stroke(page, origin, [[200, 24], [300, 100]]);
  await hold(page, 'RectangleTool', INKS.green, 2);
  await stroke(page, origin, [[330, 24], [470, 110]]);
  await hold(page, 'LineTool', INKS.black, 2);
  await stroke(page, origin, [[30, 150], [170, 210]]);
  await hold(page, 'PencilTool', INKS.black, 1);
  await stroke(page, origin, [[200, 140], [230, 190], [260, 140], [290, 190], [320, 140]], 8);
  await hold(page, 'PencilTool', INKS.red, 2);
  await stroke(page, origin, [[340, 140], [370, 190], [400, 140], [430, 190], [460, 140]], 8);
  await hold(page, 'ToothpasteTool', INKS.blue, 2);
  await stroke(page, origin, [[40, 250], [110, 230], [170, 280], [250, 250]], 10);
  await hold(page, 'SprayTool', INKS.purple, 3);
  await stroke(page, origin, [[290, 240], [340, 270], [400, 240], [460, 275]], 10);
  await hold(page, 'PencilTool', INKS.teal, 3);
  await stroke(page, origin, [[40, 320], [150, 300], [260, 330]], 10);
  await hold(page, undefined);
}

async function slideScene(page, tag, variant) {
  await page.evaluate(() => {
    if (window.slides) window.slides.fullDestroy();
    window.slides = world.openFrameWith(new SlideWdgt, new Point(640, 520), new Point(40, 40));
    window.slidePage = (function find(w) { if (w instanceof StretchablePanelWdgt) return w; for (const c of w.children) { const f = find(c); if (f) return f; } })(window.slides);
  });
  await frames(page, 5);
  const origin = await screenBoxOf(page, 'window.slidePage');
  // a rectangle widget on the slide, as its toolbar's template makes: what an eraser's mark covers
  await page.evaluate((origin) => {
    const r = new RectangleWdgt(new Point(120, 60), Color.create(90, 130, 220));
    window.slidePage.add(r);
    r.setBounds(new Rectangle(window.slidePage.left() + 330, window.slidePage.top() + 300, window.slidePage.left() + 470, window.slidePage.top() + 360));
  }, origin);
  await frames(page, 3);
  await layTheSlideScene(page, origin);
  await hold(page, 'EraserTool', undefined, 1);
  await stroke(page, origin, [[340, 345], [400, 315], [460, 345]], 8);
  await hold(page, undefined);
  const facts = await page.evaluate(() => window.slidePage.children.map((c) => c.constructor.name + (c.toolName && c.points ? ':' + c.toolName + ' ' + c.bounds.toString() + ' pts ' + c.points.length + ' size ' + c.penSizeAsMade : '')));
  const clipOf = async () => { const b = await screenBoxOf(page, 'window.slides'); return { x: Math.max(0, b[0] - 6), y: Math.max(0, b[1] - 6), width: b[2] + 12, height: b[3] + 12 }; };
  await shot(page, path.join(OUT, `slide-${variant}-${tag}-made.png`), await clipOf());
  await page.evaluate(() => { window.slides.setExtent(new Point(900, 720)); });
  await frames(page, 6);
  await shot(page, path.join(OUT, `slide-${variant}-${tag}-larger.png`), await clipOf());
  await page.evaluate(() => { window.slides.setExtent(new Point(400, 340)); });
  await frames(page, 6);
  await shot(page, path.join(OUT, `slide-${variant}-${tag}-smaller.png`), await clipOf());
  await page.evaluate(() => { window.slides.setExtent(new Point(640, 520)); });
  await frames(page, 6);
  await shot(page, path.join(OUT, `slide-${variant}-${tag}-back.png`), await clipOf());
  return facts;
}

(async () => {
  const tags = process.argv.slice(2).length ? process.argv.slice(2) : ['sw@1', 'sw@2', 'native@1', 'native@2'];
  const browser = await launch();
  try {
    for (const tag of tags) {
      const { page, errors, cfg } = await protoPage(browser, tag, { width: 1500, height: 860 });
      const facts = { tag };
      // 1. the slide, the default variant (a mark's grid is the device's; its thickness follows its box)
      facts.slide = await slideScene(page, tag, 'follows');
      // 2. the slide again, thickness kept as made
      await page.evaluate(() => { Proto.thicknessFollowsBox = false; });
      facts.slideKept = (await slideScene(page, tag, 'kept')).length;
      await page.evaluate(() => { Proto.thicknessFollowsBox = true; });
      // 3. at a pixel ratio above 1, the slide with marks on the LOGICAL grid (a grid pixel is a plane unit)
      if (cfg.dpr > 1) {
        await page.evaluate(() => { Proto.gridOffADrawing = 'logical'; });
        await slideScene(page, tag, 'logicalgrid');
        await page.evaluate(() => { Proto.gridOffADrawing = 'device'; });
        await slideScene(page, tag, 'follows');
      }
      // 4. view mode: the page's paper changes, and the tools stop
      await page.evaluate(() => { window.slides.setExtent(new Point(640, 520)); });
      await frames(page, 4);

      // 4b. a fill on the slide: inside the red ring, then the page's paper round everything; and a stroke
      //     by a finger
      {
        const pageBox = await screenBoxOf(page, 'window.slidePage');
        await hold(page, 'FillTool', [250, 220, 90, 1]);
        await page.mouse.move(pageBox[0] + 100, pageBox[1] + 70); await frames(page, 2);
        await page.mouse.down(); await frames(page, 2); await page.mouse.up(); await frames(page, 4);
        facts.fillInRing = await page.evaluate(() => Proto.lastFill && { spans: Proto.lastFill.spans, ms: Proto.lastFill.ms, box: Proto.lastFill.box });
        await hold(page, 'FillTool', [225, 240, 225, 1]);
        await page.mouse.move(pageBox[0] + 300, pageBox[1] + 385); await frames(page, 2);
        await page.mouse.down(); await frames(page, 2); await page.mouse.up(); await frames(page, 4);
        facts.fillOfPaper = await page.evaluate(() => Proto.lastFill && { spans: Proto.lastFill.spans, ms: Proto.lastFill.ms, box: Proto.lastFill.box });
        await hold(page, 'PencilTool', INKS.blue, 2);
        const before = await page.evaluate(() => window.slidePage.children.length);
        try {
          await page.touchscreen.touchStart(pageBox[0] + 40, pageBox[1] + 380); await frames(page, 3);
          for (const [x, y] of [[120, 395], [200, 370], [300, 395], [400, 372], [480, 392]]) { await page.touchscreen.touchMove(pageBox[0] + x, pageBox[1] + y); await frames(page, 2); }
          await page.touchscreen.touchEnd(); await frames(page, 4);
        } catch (e) { facts.fingerError = String(e); }
        facts.finger = await page.evaluate((before) => { const kids = window.slidePage.children; const last = kids[kids.length - 1]; return { childrenBefore: before, childrenAfter: kids.length, last: last.constructor.name + ' ' + (last.toolName || '') + ' ' + last.bounds.toString(), pointerType: world.hand.pointerType }; }, before);
        await hold(page, undefined);
        const b = await screenBoxOf(page, 'window.slides');
        await shot(page, path.join(OUT, `slide-fill-finger-${tag}.png`), { x: Math.max(0, b[0] - 6), y: Math.max(0, b[1] - 6), width: b[2] + 12, height: b[3] + 12 });
      }

      // 5. the desktop
      await hold(page, 'ToothpasteTool', INKS.green, 2);
      await stroke(page, [760, 60], [[20, 40], [90, 10], [150, 70], [240, 30]], 10);
      await hold(page, 'EllipseTool', INKS.red, 2);
      await stroke(page, [760, 60], [[280, 10], [420, 90]]);
      await hold(page, 'PencilTool', INKS.black, 1);
      await stroke(page, [760, 60], [[460, 20], [500, 80], [540, 20], [580, 80], [620, 20]], 8);
      await hold(page, undefined);
      facts.desktop = await page.evaluate(() => world.children.filter((c) => c.constructor.name === 'ProtoMarkWdgt').map((c) => c.toolName + ' ' + c.bounds.toString() + ' shadow ' + !!(c.hasShadow && c.hasShadow())));
      await shot(page, path.join(OUT, `desktop-${tag}-made.png`), { x: 740, y: 40, width: 700, height: 150 });

      // 6. the pointer: the thin pencil mark picked up by its ink and carried 60 down (a press on its box,
      //    off its ink, would land on the desktop)
      const pencil = await page.evaluate(() => { const m = world.children.filter((c) => c.constructor.name === 'ProtoMarkWdgt' && c.toolName === 'PencilTool')[0]; window.pencilMark = m; return [m.left(), m.top(), m.width(), m.height()]; });
      const before = pencil.slice();
      // on the ink: the stroke's first point, 1 px off (within the slack)
      await page.mouse.move(760 + 460 + 1, 60 + 20 + 2); await frames(page, 2);
      await page.mouse.down(); await frames(page, 2);
      await page.mouse.move(760 + 470, 60 + 60, { steps: 6 }); await frames(page, 2);
      await page.mouse.move(760 + 470, 60 + 90, { steps: 6 }); await frames(page, 2);
      await page.mouse.up(); await frames(page, 4);
      facts.pickedUp = await page.evaluate((before) => { const m = window.pencilMark; return { before, after: [m.left(), m.top(), m.width(), m.height()], parent: m.parent && m.parent.constructor.name }; }, before);
      await shot(page, path.join(OUT, `desktop-${tag}-moved.png`), { x: 740, y: 40, width: 700, height: 220 });
      // 6b. a fill on the desktop, inside the red ring
      await hold(page, 'FillTool', [250, 220, 90, 1]);
      await page.mouse.move(1110, 110); await frames(page, 2);
      await page.mouse.down(); await frames(page, 2); await page.mouse.up(); await frames(page, 4);
      facts.fillOnDesktop = await page.evaluate(() => Proto.lastFill && { spans: Proto.lastFill.spans, ms: Proto.lastFill.ms, box: Proto.lastFill.box });
      await hold(page, undefined);
      await shot(page, path.join(OUT, `desktop-${tag}-filled.png`), { x: 740, y: 40, width: 700, height: 220 });

      // 7. a mark dropped on a drawing is stamped and handed back, as any widget is
      await page.evaluate(() => { window.draw = ImageWdgt.openInWindowAt(new Point(760, 300)); });
      await frames(page, 5);
      const canvasBox = await screenBoxOf(page, 'window.draw.workpiece()');
      const ellipse = await page.evaluate(() => { const m = world.children.filter((c) => c.constructor.name === 'ProtoMarkWdgt' && c.toolName === 'EllipseTool')[0]; window.ellipseMark = m; return [m.left(), m.top(), m.width(), m.height()]; });
      // press on the ring's left edge, half way down
      const pressAt = [ellipse[0] + 1, ellipse[1] + Math.floor(ellipse[3] / 2)];
      await page.mouse.move(pressAt[0], pressAt[1]); await frames(page, 2);
      await page.mouse.down(); await frames(page, 2);
      await page.mouse.move(pressAt[0] + 10, pressAt[1] + 60, { steps: 5 }); await frames(page, 2);
      await page.mouse.move(canvasBox[0] + 80, canvasBox[1] + 90, { steps: 10 }); await frames(page, 3);
      await page.mouse.up(); await frames(page, 6);
      facts.droppedOnDrawing = await page.evaluate(() => ({ markParent: window.ellipseMark.parent && window.ellipseMark.parent.constructor.name, drawingCanUndo: window.draw.workpiece().canUndo() }));
      await shot(page, path.join(OUT, `drop-${tag}.png`), { x: 740, y: 280, width: 720, height: 560 });
      // 7b. a stroke begun on the desktop and carried over a window: the mark is the desktop's, in front
      await hold(page, 'PencilTool', INKS.red, 2);
      await stroke(page, [0, 0], [[745, 600], [850, 650], [1000, 600]], 8);
      await hold(page, undefined);
      facts.overWindow = await page.evaluate(() => { const m = Proto.lastMark; return m && { parent: m.parent && m.parent.constructor.name, bounds: m.bounds.toString() }; });
      await shot(page, path.join(OUT, `over-window-${tag}.png`), { x: 700, y: 540, width: 420, height: 160 });
      await page.evaluate(() => { if (Proto.lastMark) Proto.lastMark.fullDestroy(); });
      await frames(page, 2);

      // 8. a turned slide: a stroke lands under the pointer in the page's own plane
      await page.evaluate(() => { window.draw.fullDestroy(); window.slides.setRotationDegrees(20); });
      await frames(page, 6);
      await hold(page, 'PencilTool', INKS.purple, 2);
      const centre = await page.evaluate(() => { const b = window.slides.parent && window.slides.parent !== world ? window.slides.parent : window.slides; const p = window.slidePage.localPointToScreen(window.slidePage.center()); return [p.x, p.y]; });
      await stroke(page, centre, [[-120, 150], [-40, 110], [40, 170], [120, 120]], 10);
      await hold(page, 'EllipseTool', INKS.purple, 2);
      await stroke(page, centre, [[-60, -40], [60, 60]], 6);
      await hold(page, undefined);
      facts.turned = await page.evaluate(() => window.slidePage.children.filter((c) => c.toolName && c.points).slice(-2).map((c) => c.toolName + ' ' + c.bounds.toString()));
      await shot(page, path.join(OUT, `turned-${tag}.png`), { x: 0, y: 0, width: 760, height: 700 });

      facts.errors = errors.slice(0, 10);
      console.log(JSON.stringify(facts, null, 1));
      fs.writeFileSync(path.join(OUT, `pictures-${tag}.json`), JSON.stringify(facts, null, 1));
      await page.close();
    }
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
