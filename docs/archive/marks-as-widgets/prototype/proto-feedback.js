'use strict';
// A TOOL'S FEEDBACK OFF THE GLASS: the nib's outline under a resting pointer and a shape's preview, shown by a
// small ephemeral widget on the surface (Proto.feedbackAsWidget), on a slide, on the desktop and on a turned
// slide; where it goes away; and what a hover move costs with a pen in hand over the bare desktop.
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 600 node .scratch/marks-as-widgets/proto-feedback.js [tag ...]
const { path, fs, launch, protoPage, frames, shot } = require('./proto-lib.js');
const OUT = path.join(__dirname, process.env.OUT_DIR || 'out');
fs.mkdirSync(OUT, { recursive: true });

const hold = (page, tool, rgba, step) => page.evaluate((tool, rgba, step) => {
  world.user.holdDrawingChoice('tool', tool);
  if (rgba) world.user.holdDrawingChoice('ink', Color.create(...rgba));
  if (step) world.user.holdDrawingChoice('sizeStep', step);
}, tool, rgba, step);
const feedbackNow = (page) => page.evaluate(() => Proto.feedback ? Proto.feedback.parent.constructor.name + ' ' + Proto.feedback.bounds.toString() + (Proto.feedback.isEphemeral() ? ' ephemeral' : ' NOT EPHEMERAL') : 'none');
const stats = (t) => { const s = t.slice().sort((a, b) => a - b); return s.length ? { cycles: s.length, median: +s[Math.floor(s.length / 2)].toFixed(1), p90: +s[Math.floor(s.length * 0.9)].toFixed(1), max: +s[s.length - 1].toFixed(1) } : { cycles: 0 }; };

(async () => {
  const tags = process.argv.slice(2).length ? process.argv.slice(2) : ['sw@1', 'sw@2', 'native@1', 'native@2'];
  const browser = await launch();
  try {
    for (const tag of tags) {
      const { page, errors } = await protoPage(browser, tag);
      const facts = {};
      await page.evaluate(() => {
        Proto.feedbackAsWidget = true;
        Proto.gridOffADrawing = 'logical';
        const cycle = world.doOneCycle;
        world.doOneCycle = function () { const t = performance.now(); const r = cycle.apply(this, arguments); if (Proto.cycleTimes) Proto.cycleTimes.push(performance.now() - t); return r; };
        window.slides = world.openFrameWith(new SlideWdgt, new Point(640, 520), new Point(40, 40));
        window.slidePage = (function find(w) { if (w instanceof StretchablePanelWdgt) return w; for (const c of w.children) { const f = find(c); if (f) return f; } })(window.slides);
      });
      await frames(page, 5);
      const origin = await page.evaluate(() => { const w = window.slidePage; const tl = w.localPointToScreen(w.position()); return [tl.x, tl.y]; });
      const at = (x, y) => [origin[0] + x, origin[1] + y];

      // 1. the nib's outline under a resting pointer, on a slide: three pens, at their largest and smallest
      const row = [];
      for (const [tool, step, x] of [['PencilTool', 3, 60], ['PencilTool', 1, 110], ['ToothpasteTool', 3, 170], ['EraserTool', 3, 250], ['EraserTool', 1, 320]]) {
        await hold(page, tool, [200, 30, 30, 1], step);
        await page.mouse.move(...at(x, 60), { steps: 4 });
        await frames(page, 3);
        row.push(tool + '@' + step + ': ' + await feedbackNow(page));
        await page.screenshot({ path: path.join(OUT, `feedback-${tag}-slide-${tool}-${step}.png`), clip: { x: origin[0] + x - 40, y: origin[1] + 20, width: 80, height: 80 } });
      }
      facts.slideHover = row;
      // ...and the tools that show none
      await hold(page, 'EllipseTool', [200, 30, 30, 1], 2);
      await page.mouse.move(...at(200, 200), { steps: 3 });
      await frames(page, 3);
      facts.ellipseHover = await feedbackNow(page);

      // 2. a shape's preview while its stroke is open, and after its release
      await page.mouse.move(...at(120, 180));
      await frames(page, 2);
      await page.mouse.down();
      await frames(page, 2);
      await page.mouse.move(...at(300, 300), { steps: 6 });
      await frames(page, 3);
      facts.ellipsePreviewMidStroke = await feedbackNow(page);
      facts.markMidStroke = await page.evaluate(() => Proto.current ? Proto.current.mark.bounds.toString() : 'none');
      await shot(page, path.join(OUT, `feedback-${tag}-slide-ellipse-mid.png`), { x: origin[0], y: origin[1], width: 560, height: 420 });
      await page.mouse.up();
      await frames(page, 3);
      facts.afterRelease = await feedbackNow(page);
      facts.markKept = await page.evaluate(() => Proto.lastMark ? Proto.lastMark.bounds.toString() : 'none');
      await shot(page, path.join(OUT, `feedback-${tag}-slide-ellipse-after.png`), { x: origin[0], y: origin[1], width: 560, height: 420 });

      // 3. over a widget on the slide (paper with a tool in hand), over the window's bar (chrome), with an
      //    empty hand
      await page.evaluate(() => { const r = new RectangleWdgt(new Point(120, 60), Color.create(90, 130, 220)); window.slidePage.add(r); r.setBounds(new Rectangle(window.slidePage.left() + 380, window.slidePage.top() + 40, window.slidePage.left() + 500, window.slidePage.top() + 100)); });
      await hold(page, 'ToothpasteTool', [200, 30, 30, 1], 2);
      await page.mouse.move(...at(440, 70), { steps: 3 });
      await frames(page, 3);
      facts.overAWidgetOnTheSlide = await feedbackNow(page);
      await page.screenshot({ path: path.join(OUT, `feedback-${tag}-slide-over-widget.png`), clip: { x: origin[0] + 360, y: origin[1] + 20, width: 170, height: 100 } });
      const bar = await page.evaluate(() => { const b = window.slides; const tl = b.localPointToScreen(b.position()); return [tl.x + b.width() / 2, tl.y + 12]; });
      await page.mouse.move(bar[0], bar[1], { steps: 3 });
      await frames(page, 3);
      facts.overTheWindowBar = await feedbackNow(page);
      await page.mouse.move(...at(440, 70), { steps: 3 });
      await frames(page, 3);
      await hold(page, undefined);
      await frames(page, 3);
      facts.backOnTheSlideThenHandEmptied = await feedbackNow(page);
      await page.mouse.move(...at(430, 80), { steps: 2 });
      await frames(page, 3);
      facts.emptyHandMoved = await feedbackNow(page);

      // 4. the desktop: the outline, and what a hover move costs there (a sheet over the desktop would repaint
      //    the screen at each move; this repaints the nib's box)
      await hold(page, 'ToothpasteTool', [20, 120, 60, 1], 3);
      await page.mouse.move(900, 500, { steps: 3 });
      await frames(page, 3);
      facts.desktopHover = await feedbackNow(page);
      await page.screenshot({ path: path.join(OUT, `feedback-${tag}-desktop.png`), clip: { x: 840, y: 440, width: 120, height: 120 } });
      await page.evaluate(() => { Proto.cycleTimes = []; });
      for (let i = 0; i < 60; i++) { await page.mouse.move(800 + i * 6, 480 + (i % 7) * 9); await frames(page, 1); }
      facts.hoverCostOnDesktopWithAPen = stats(await page.evaluate(() => { const t = Proto.cycleTimes; Proto.cycleTimes = undefined; return t; }));
      await hold(page, undefined);
      await page.mouse.move(900, 500, { steps: 2 });
      await frames(page, 3);
      await page.evaluate(() => { Proto.cycleTimes = []; });
      for (let i = 0; i < 60; i++) { await page.mouse.move(800 + i * 6, 480 + (i % 7) * 9); await frames(page, 1); }
      facts.hoverCostOnDesktopEmptyHand = stats(await page.evaluate(() => { const t = Proto.cycleTimes; Proto.cycleTimes = undefined; return t; }));

      // 5. a turned slide
      await page.evaluate(() => { window.slides.setRotationDegrees(20); });
      await frames(page, 6);
      await hold(page, 'EraserTool', [0, 0, 0, 1], 3);
      const centre = await page.evaluate(() => { const p = window.slidePage.localPointToScreen(window.slidePage.center()); return [p.x, p.y]; });
      await page.mouse.move(centre[0], centre[1], { steps: 4 });
      await frames(page, 4);
      facts.turnedHover = await feedbackNow(page);
      await page.screenshot({ path: path.join(OUT, `feedback-${tag}-turned.png`), clip: { x: centre[0] - 60, y: centre[1] - 60, width: 120, height: 120 } });
      await hold(page, undefined);

      // 6. a save and a copy leave the feedback out: the slide's children as a copy carries them
      await hold(page, 'PencilTool', [0, 0, 0, 1], 3);
      await page.mouse.move(centre[0] + 10, centre[1] + 10, { steps: 2 });
      await frames(page, 4);
      facts.beforeCopy = await page.evaluate(() => window.slidePage.children.map((c) => c.constructor.name).join(','));
      facts.inACopy = await page.evaluate(() => { const copy = window.slidePage.fullCopy(); const names = copy.children.map((c) => c.constructor.name).join(','); copy.fullDestroy(); return names; });
      await hold(page, undefined);

      facts.errors = errors.slice(0, 8);
      console.log('\n== ' + tag + '\n' + JSON.stringify(facts, null, 1));
      console.log('   console errors: ' + errors.length);
      fs.writeFileSync(path.join(OUT, `feedback-${tag}.json`), JSON.stringify(facts, null, 1));
      await page.close();
    }
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
