'use strict';
// SCENARIOS 5: A TURNED PAGE, AND A WIDGET THAT HAS SINCE LEFT.
//   node .scratch/undo-of-moves-and-resizes/scenarios5.js turned [key=value ...]     the Slides window turned 20 degrees: a shape dragged within its page (the pick-out path)
//   node .scratch/undo-of-moves-and-resizes/scenarios5.js left   [key=value ...]     a shape moved, then dragged out to the desktop and back; another deleted; another destroyed
//   node .scratch/undo-of-moves-and-resizes/scenarios5.js left-baseline              the same on today's product
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const MODE = process.argv[2] || 'turned';
const OPTS = {};
for (const a of process.argv.slice(3)) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const OUT = path.join(__dirname, 'out');
const PROTO = !/baseline/.test(MODE);
(async () => {
  console.log('MODE: ' + MODE + ' ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: PROTO });
    await page.evaluate((opts) => {
      if (window.Proto) Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(240, 160));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.uniqueIDString()) : 'nothing');
      window.kids = (s) => s.children.filter((c) => !/Launcher|Opener|Shortcut|Clock|ImageWdgt|Handle|Caret|Folder|Icon/.test(c.constructor.name) && !(c._dropPolicyProxy() instanceof SlideWdgt)).map((c) => { const w = c._dropPolicyProxy(); return name_(w) + (c !== w ? ' in ' + c.constructor.name : '') + '@' + c.position().subtract(s.position()).toString() + ' ' + c.extent().toString() + (w.rotationDegrees() ? ' turned ' + w.rotationDegrees() : ''); });
      window.state = (label) => {
        const pg = window.slides.workpiece();
        const subject = world.undoSubject();
        return label + '\n   focus=' + name_(world.editorFocusWdgt) + ' | undoSubject=' + name_(subject) + ' canUndo=' + (subject ? subject.canUndo() : '-') + ' canRedo=' + (subject ? subject.canRedo() : '-') + ' | page canUndo=' + pg.canUndo() + ' canRedo=' + pg.canRedo() + ' | desktop canUndo=' + world.canUndo() + ' canRedo=' + world.canRedo()
          + '\n   page (back to front): ' + JSON.stringify(kids(pg)) + ' | loose on the desktop: ' + JSON.stringify(kids(world))
          + '\n   bin=' + JSON.stringify(world.binContents().map((c) => name_(c._dropPolicyProxy())))
          + (window.Proto ? '\n   log=' + JSON.stringify(Proto.log.splice(0)) : '');
      };
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.screenOf = (w, dx, dy) => { const p = w.localPointToScreen(w.center().add(new Point(dx || 0, dy || 0))); return [Math.round(p.x), Math.round(p.y)]; };
      window.onPage = (fx, fy) => { const pg = slides.workpiece(); const p = pg.localPointToScreen(pg.position().add(new Point(Math.round(pg.width() * fx), Math.round(pg.height() * fy)))); return [Math.round(p.x), Math.round(p.y)]; };
      window.rects = () => world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof RectangleWdgt && !(w.parent instanceof GlassBoxBottomWdgt) && !world.binContents().some((b) => b === w || b.isAncestorOf(w)));
    }, OPTS);
    await frames(page, 8);
    const say = async (label) => console.log(await page.evaluate((l) => state(l), label));

    if (MODE === 'turned') {
      await page.evaluate(() => { slides.setRotationDegrees(20); });
      await frames(page, 8);
      let cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
      await drag(page, cell, await page.evaluate(() => onPage(0.3, 0.35)));
      await page.evaluate(() => { window.R1 = rects()[0]; });
      await say('0. the window turned 20 degrees; a rectangle made on its page');
      await shot(page, path.join(OUT, 's5-turned-0.png'));
      await drag(page, await page.evaluate(() => screenOf(R1)), await page.evaluate(() => onPage(0.7, 0.65)));
      await say('1. the rectangle dragged across the turned page');
      await shot(page, path.join(OUT, 's5-turned-1-moved.png'));
      await chord(page, false); await say('2. Cmd+Z');
      await shot(page, path.join(OUT, 's5-turned-2-undone.png'));
      await chord(page, true); await say('3. Shift+Cmd+Z');
      await shot(page, path.join(OUT, 's5-turned-3-redone.png'));
      await page.evaluate(() => { R1.showResizeAndMoveHandlesAndLayoutAdjusters(); window.handleCentre = (type) => { const h = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof HandleWdgt && w.type === type && w.target === R1)[0]; const p = h.localPointToScreen(h.center()); return [Math.round(p.x), Math.round(p.y)]; }; });
      await frames(page, 6);
      const h = await page.evaluate(() => handleCentre('resizeBothDimensionsHandle'));
      await drag(page, h, [h[0] + 40, h[1] + 50]);
      await say('4. its corner handle dragged on the turned page');
      await chord(page, false); await say('5. Cmd+Z');
      await chord(page, true); await say('6. Shift+Cmd+Z');
      await shot(page, path.join(OUT, 's5-turned-6.png'));
      // the window straightened between a step and its undo
      await page.evaluate(() => { slides.setRotationDegrees(0); });
      await frames(page, 8);
      await say('7. the window straightened');
      await chord(page, false); await say('8. Cmd+Z');
      await chord(page, false); await say('9. Cmd+Z');
      await shot(page, path.join(OUT, 's5-turned-9.png'));
    } else {
      const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
      await drag(page, cell, await page.evaluate(() => onPage(0.3, 0.3)));
      await page.evaluate(() => { window.R1 = rects()[0]; });
      await drag(page, cell, await page.evaluate(() => onPage(0.6, 0.6)));
      await page.evaluate(() => { window.R2 = rects().filter((r) => r !== R1)[0]; });
      await drag(page, await page.evaluate(() => screenOf(R1, -60, -40)), await page.evaluate(() => onPage(0.25, 0.7)));
      await say('0. R1 then R2 made on the page; R1 dragged within the page');
      // R1 leaves for the desktop
      await drag(page, await page.evaluate(() => screenOf(R1, -60, -40)), [1150, 300]);
      await say('1. R1 dragged out of the page onto the desktop');
      await chord(page, false); await say('2. Cmd+Z right after');
      await chord(page, true); await say('3. Shift+Cmd+Z');
      await click(page, await page.evaluate(() => onPage(0.9, 0.1)));
      await say('4. a click on the bare page');
      await chord(page, false); await say('5. Cmd+Z');
      await chord(page, true); await say('6. Shift+Cmd+Z');
      // R1 comes back
      await drag(page, await page.evaluate(() => screenOf(R1, -60, -40)), await page.evaluate(() => onPage(0.5, 0.25)));
      await say('7. R1 dragged back onto the page, at a new place');
      await chord(page, false); await say('8. Cmd+Z right after');
      await shot(page, path.join(OUT, 's5-' + MODE + '-8.png'));
      await chord(page, true); await say('9. Shift+Cmd+Z');
      // R1 deleted by its menu row ("Delete" calls close), R2 moved, then Cmd+Z twice
      await page.evaluate(() => { R1.close(); });
      await frames(page, 6);
      await say('10. R1 deleted by the person (its menu row)');
      await drag(page, await page.evaluate(() => screenOf(R2, -60, -40)), await page.evaluate(() => onPage(0.3, 0.45)));
      await say('11. R2 dragged within the page');
      await chord(page, false); await say('12. Cmd+Z');
      await chord(page, false); await say('13. Cmd+Z');
      await chord(page, false); await say('14. Cmd+Z');
      await chord(page, true); await chord(page, true); await say('15. Shift+Cmd+Z twice');
      // R2 destroyed outright
      await page.evaluate(() => { R2.fullDestroy(); });
      await frames(page, 6);
      await say('16. R2 destroyed');
      await chord(page, false); await say('17. Cmd+Z');
    }
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
