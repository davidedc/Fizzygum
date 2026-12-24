'use strict';
// SCENARIOS 1: a move by drag on a slide's page, today and on the prototype.
//   node .scratch/undo-of-moves-and-resizes/scenarios1.js baseline|proto [key=value ...]     (Proto.opts overrides)
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const MODE = process.argv[2] || 'baseline';
const OPTS = {};
for (const a of process.argv.slice(3)) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log('MODE: ' + MODE + ' ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: MODE === 'proto' });
    await page.evaluate((opts) => {
      if (window.Proto) Object.assign(Proto.opts, opts);
      const P = (x, y) => new Point(x, y);
      window.slides = world.openFrameWith(new SlideWdgt, P(700, 520), P(40, 60));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.uniqueIDString()) : 'nothing');
      window.kids = (s) => s.children.filter((c) => !/Launcher|Opener|Shortcut|Clock|SlideWdgt|ImageWdgt|Handle|Caret|Folder|Icon/.test(c.constructor.name)).map((c) => { const w = c._dropPolicyProxy(); return name_(w) + '@' + c.position().subtract(s.position()).toString() + ' ' + c.extent().toString() + (w.rotationDegrees() ? ' turned ' + w.rotationDegrees() : ''); });
      window.state = (label) => {
        const pg = window.slides.workpiece();
        const subject = world.undoSubject();
        return label + '\n   focus=' + name_(world.editorFocusWdgt) + ' | undoSubject=' + name_(subject) + ' canUndo=' + (subject ? subject.canUndo() : '-') + ' canRedo=' + (subject ? subject.canRedo() : '-')
          + '\n   page (back to front): ' + JSON.stringify(kids(pg))
          + '\n   desktop loose: ' + JSON.stringify(kids(world))
          + '\n   bin=' + JSON.stringify(world.binContents().map((c) => name_(c._dropPolicyProxy())))
          + (window.Proto ? '\n   log=' + JSON.stringify(Proto.log.splice(0)) : '');
      };
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.centreOf = (w) => { const p = w.localPointToScreen(w.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.rects = () => slides.workpiece().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt);
    }, OPTS);
    await frames(page, 8);
    const say = async (label) => console.log(await page.evaluate((l) => state(l), label));
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    await drag(page, cell, [300, 260]);
    await drag(page, cell, [340, 300]);
    await page.evaluate(() => { window.R1 = rects()[0]; window.R2 = rects()[1]; });
    await say('0. two rectangles made on the page, R1 then R2, R2 partly over R1');
    await shot(page, path.join(OUT, MODE + '-s1-0.png'));

    // 1. R1 dragged across the page
    let at = await page.evaluate(() => { const p = R1.localPointToScreen(R1.position().add(new Point(8, 8))); return [p.x, p.y]; });
    await drag(page, at, [at[0] + 220, at[1] + 90]);
    await say('1. R1 dragged across the page (it is now in front of R2)');
    await shot(page, path.join(OUT, MODE + '-s1-1-moved.png'));
    await chord(page, false);
    await say('2. Cmd+Z');
    await shot(page, path.join(OUT, MODE + '-s1-2-undone.png'));
    await chord(page, true);
    await say('3. Shift+Cmd+Z');
    await chord(page, false); await say('4. Cmd+Z');
    await chord(page, false); await say('5. Cmd+Z');
    await chord(page, false); await say('6. Cmd+Z');
    await chord(page, false); await say('7. Cmd+Z (nothing left)');
    await chord(page, true); await say('8. Shift+Cmd+Z');
    await chord(page, true); await say('9. Shift+Cmd+Z');
    await chord(page, true); await say('10. Shift+Cmd+Z');
    await shot(page, path.join(OUT, MODE + '-s1-10-redone.png'));

    // two drags in a row, then a drag back to the very place
    at = await page.evaluate(() => { const p = R2.localPointToScreen(R2.position().add(new Point(8, 8))); return [p.x, p.y]; });
    await drag(page, at, [at[0] - 150, at[1] + 120]);
    at = await page.evaluate(() => { const p = R2.localPointToScreen(R2.position().add(new Point(8, 8))); return [p.x, p.y]; });
    await drag(page, at, [at[0] + 40, at[1] - 60]);
    await say('11. R2 dragged twice in a row');
    await chord(page, false); await say('12. Cmd+Z');
    await chord(page, false); await say('13. Cmd+Z');
    await chord(page, true); await chord(page, true); await say('14. Shift+Cmd+Z twice');
    at = await page.evaluate(() => { const p = R2.localPointToScreen(R2.position().add(new Point(8, 8))); return [p.x, p.y]; });
    await page.mouse.move(at[0], at[1]); await frames(page, 2); await page.mouse.down(); await frames(page, 2);
    await page.mouse.move(at[0] + 60, at[1] + 60, { steps: 6 }); await frames(page, 2);
    await page.mouse.move(at[0], at[1], { steps: 6 }); await frames(page, 3); await page.mouse.up(); await frames(page, 4);
    await say('15. R2 dragged away and back to the very place, in one drag');
    await chord(page, false); await say('16. Cmd+Z');
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
