'use strict';
// First contact: does the prototype install, what clashes would a merged class meet, what does a Slides
// window look like inside, and does a real pointer stroke reach the hand's stroke host?
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 300 node .scratch/marks-as-widgets/proto-explore.js
const { path, launch, protoPage, frames, mouseStroke, shot } = require('./proto-lib.js');
const OUT = path.join(__dirname, 'out');
require('fs').mkdirSync(OUT, { recursive: true });

(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, process.argv[2] || 'sw@1');
    const facts = await page.evaluate(() => {
      const P = (x, y) => new Point(x, y);
      const out = {};
      out.pixelRatio = ceilPixelRatio;
      out.nameClashes = Proto.nameClashes();
      out.worldIsFrame = !!(world.isFrame && world.isFrame());
      // a Slides window
      const slides = world.openFrameWith(new SlideWdgt, P(460, 400), P(120, 120));
      window.slides = slides;
      const chain = [];
      let each = slides.contents;
      while (each) { chain.push(each.constructor.name + ' [' + each.bounds.toString() + ']'); each = (each.children || []).find((c) => /Stretchable|Panel/.test(c.constructor.name)); }
      out.slideChain = chain;
      const page = slides.contents.topWdgtSuchThat ? undefined : undefined;
      const all = []; (function walk(w, depth) { all.push('  '.repeat(depth) + w.constructor.name); if (depth < 3) for (const c of w.children) walk(c, depth + 1); })(slides, 0);
      out.slidesTree = all.slice(0, 40);
      // a Draw window
      const draw = ImageWdgt.openInWindowAt(P(640, 120));
      window.draw = draw;
      out.drawCanvas = draw.workpiece().constructor.name + ' [' + draw.workpiece().bounds.toString() + ']';
      out.drawHolderTool = ToolbarWdgt.holderOfDrawingPieceFor(draw.workpiece(), 'tool').heldDrawingChoice('tool');
      out.personTool = world.user.heldDrawingChoice('tool');
      return out;
    });
    console.log(JSON.stringify(facts, null, 2));
    await frames(page, 5);

    // where is the slide's page on screen?
    const where = await page.evaluate(() => {
      const pageWdgt = (function find(w) { if (w instanceof StretchablePanelWdgt) return w; for (const c of w.children) { const f = find(c); if (f) return f; } })(window.slides);
      window.slidePage = pageWdgt;
      const canvas = window.draw.workpiece();
      const b = (w) => { const tl = w.localPointToScreen(w.position()); return [tl.x, tl.y, w.width(), w.height()]; };
      return { slide: b(pageWdgt), canvas: b(canvas), slideEdit: !pageWdgt.sitsInViewModeContent(), canvasEdit: !canvas.sitsInViewModeContent() };
    });
    console.log('where', JSON.stringify(where));

    // a real stroke on the slide with the person holding the pencil, then the ellipse
    const [sx, sy] = where.slide;
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'PencilTool'); world.user.holdDrawingChoice('ink', Color.create(200, 30, 30)); });
    await mouseStroke(page, [[sx + 30, sy + 30], [sx + 60, sy + 80], [sx + 120, sy + 40], [sx + 160, sy + 100]], { steps: 4 });
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'EllipseTool'); });
    await mouseStroke(page, [[sx + 180, sy + 40], [sx + 230, sy + 70], [sx + 300, sy + 150]], { steps: 4 });
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'ToothpasteTool'); world.user.holdDrawingChoice('ink', Color.create(30, 90, 200)); });
    await mouseStroke(page, [[sx + 40, sy + 180], [sx + 100, sy + 150], [sx + 160, sy + 200], [sx + 240, sy + 170]], { steps: 6 });
    // and on the Draw window's drawing, with the window's own tool (the pencil it was born holding)
    const [cx, cy] = where.canvas;
    await mouseStroke(page, [[cx + 30, cy + 30], [cx + 90, cy + 60], [cx + 60, cy + 120]], { steps: 4 });
    // and on the bare desktop
    await mouseStroke(page, [[200, 620], [260, 580], [330, 640], [420, 600]], { steps: 6 });
    const after = await page.evaluate(() => {
      const marksOf = (w) => w.children.filter((c) => c.constructor.name === 'ProtoMarkWdgt').map((c) => c.toolName + ' [' + c.bounds.toString() + '] points ' + c.points.length);
      return { onSlide: marksOf(window.slidePage), onWorld: marksOf(world), onCanvas: marksOf(window.draw.workpiece()), drawUndo: window.draw.workpiece().canUndo(), log: Proto.log };
    });
    console.log(JSON.stringify(after, null, 2));
    await shot(page, path.join(OUT, 'explore.png'));
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
